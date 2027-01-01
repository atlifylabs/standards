//! Cross-repository verification. Uses only private temporary directories and
//! a loopback-only Heim daemon, never installed application profiles.
mod drafts;
mod listening;
use anyhow::{Context, Result, ensure};
use atlify_heim::{App, Replica, enroll};
use drafts::Drafts;
use listening::{Library, Position};
use std::{
    collections::BTreeMap,
    io::{BufRead, BufReader},
    net::{SocketAddr, UdpSocket},
    path::{Path, PathBuf},
    process::{Child, Command, Stdio},
};

struct Running(Child);
impl Drop for Running {
    fn drop(&mut self) {
        let _ = self.0.kill();
        let _ = self.0.wait();
    }
}
fn heim(root: &Path) -> Result<Command> {
    let mut cmd = Command::new(
        std::env::var_os("HEIM_TEST_BIN").context("set HEIM_TEST_BIN to a Heim executable")?,
    );
    cmd.env("HEIM_DATA_DIR", root.join("home"))
        .env_remove("HEIM_BIND")
        .env_remove("HEIM_LOCAL_ONLY")
        .env_remove("HEIM_QUOTA_MB");
    Ok(cmd)
}
fn devices(root: &Path, app: App, addr: SocketAddr) -> Result<(PathBuf, PathBuf)> {
    let a = root.join(format!("{}-phone", app.as_str()));
    let b = root.join(format!("{}-desktop", app.as_str()));
    let share = a.join("membership.json");
    for (dir, join) in [(&a, None), (&b, Some(share.as_path()))] {
        let out = heim(root)?.arg("pair").output()?;
        ensure!(out.status.success(), "could not issue test ticket");
        let id = enroll(dir, app, addr, std::str::from_utf8(&out.stdout)?, join)?;
        ensure!(
            heim(root)?
                .args(["allow", &id.to_string()])
                .output()?
                .status
                .success(),
            "could not allow test client"
        );
    }
    Ok((a, b))
}

async fn check_drafts((a, b): (PathBuf, PathBuf)) -> Result<()> {
    let left = Drafts::open(&a, 11)?;
    let right = Drafts::open(&b, 32)?;
    let mut one = Replica::open(&a, App::Skriv)?;
    left.edit(&mut one, "Meet at the lake", 1)?;
    left.sync(&mut one, 2).await?;
    drop(one);
    let mut two = Replica::open(&b, App::Skriv)?;
    right.sync(&mut two, 3).await?;
    ensure!(right.text()? == "Meet at the lake");
    // Concurrent edits on different devices before either reconnects.
    let mut one = Replica::open(&a, App::Skriv)?;
    left.edit(&mut one, "Meet at the lake at six", 4)?;
    right.edit(&mut two, "Please meet at the lake", 4)?;
    left.sync(&mut one, 5).await?;
    right.sync(&mut two, 6).await?;
    left.sync(&mut one, 7).await?;
    let text = left.text()?;
    ensure!(
        text == right.text()? && text.contains("Please") && text.contains("six"),
        "concurrent edit lost"
    );
    right.edit(&mut two, "", 8)?;
    right.sync(&mut two, 9).await?;
    left.sync(&mut one, 10).await?;
    ensure!(left.text()?.is_empty());
    ensure!(left.sync(&mut one, 11).await?.received == 0);
    println!("Skriv passed · delayed draft, concurrent edits, clear, duplicate suppression");
    Ok(())
}

async fn check_lytt((a, b): (PathBuf, PathBuf)) -> Result<()> {
    // The test catalog assigns these IDs at import, independently of filenames.
    let item = [7u8; 32];
    let other = [9u8; 32];
    let catalog = |prefix: &str| {
        BTreeMap::from([
            (item, format!("{prefix}/a.mp3")),
            (other, format!("{prefix}/b.mp3")),
        ])
    };
    let mut phone = Library::open(&a, catalog("Music"))?;
    let mut desktop = Library::open(&b, catalog("Episodes"))?;
    let mut one = Replica::open(&a, App::Lytt)?;
    let mut two = Replica::open(&b, App::Lytt)?;
    let initial: Position =
        serde_json::from_str(r#"{"position_ms":1450321,"last_played_at":8000,"listened":false}"#)?;
    phone.observe(&mut one, item, initial.clone())?;
    phone.observe(
        &mut one,
        other,
        Position {
            position_ms: 0,
            listened: true,
            last_played_at: 8001,
        },
    )?;
    phone.sync(&mut one).await?;
    drop(one);
    desktop.sync(&mut two).await?;
    drop(desktop);
    let mut desktop = Library::open(&b, catalog("Episodes"))?;
    ensure!(desktop.get(item) == Some(&initial));
    let ep = desktop.desktop_projection(item)?;
    ensure!(ep.in_progress() && ep.playback_pos_secs == 1450);
    let mut one = Replica::open(&a, App::Lytt)?;
    // Two devices write without seeing each other. The later rewind wins.
    phone.observe(
        &mut one,
        item,
        Position {
            listened: false,
            position_ms: 1600000,
            last_played_at: 8100,
        },
    )?;
    desktop.observe(
        &mut two,
        item,
        Position {
            listened: false,
            position_ms: 7500,
            last_played_at: 8200,
        },
    )?;
    desktop.sync(&mut two).await?;
    phone.sync(&mut one).await?;
    desktop.sync(&mut two).await?;
    ensure!(desktop.get(item) == phone.get(item) && desktop.get(item).unwrap().position_ms == 7500);
    phone.observe(
        &mut one,
        item,
        Position {
            listened: true,
            position_ms: 0,
            last_played_at: 8300,
        },
    )?;
    phone.sync(&mut one).await?;
    desktop.sync(&mut two).await?;
    ensure!(desktop.desktop_projection(item)?.listened);
    desktop.observe(
        &mut two,
        item,
        Position {
            listened: false,
            position_ms: 0,
            last_played_at: 8400,
        },
    )?;
    desktop.sync(&mut two).await?;
    phone.sync(&mut one).await?;
    let ep = phone.desktop_projection(item)?;
    ensure!(!ep.listened && !ep.in_progress() && phone.desktop_projection(other)?.listened);
    ensure!(phone.sync(&mut one).await?.received == 0);
    println!(
        "Lytt passed · position to the millisecond, restart, rewind, listened, reset, unrelated item preserved"
    );
    Ok(())
}

#[tokio::main(flavor = "current_thread")]
async fn main() -> Result<()> {
    let dir = tempfile::tempdir()?;
    let root = dir.path();
    let addr = UdpSocket::bind("127.0.0.1:0")?.local_addr()?;
    let s = devices(root, App::Skriv, addr)?;
    let l = devices(root, App::Lytt, addr)?;
    let mut home = Running(
        heim(root)?
            .args(["start", "--local-only", "--bind", &addr.to_string()])
            .stdout(Stdio::piped())
            .spawn()?,
    );
    let mut ready = String::new();
    BufReader::new(home.0.stdout.as_mut().context("daemon output")?).read_line(&mut ready)?;
    ensure!(ready.contains("online"), "temporary daemon did not start");
    check_drafts(s).await?;
    check_lytt(l).await?;
    Ok(())
}

//! Only a catalog identifier and a bookmark cross the wire. Desktop and
//! Kompakt may have different paths for the same media item.
use anyhow::{Context, Result, ensure};
use atlify_heim::{App, Replica, Report};
use lytt_core::{Episode, store::Store};
use serde::{Deserialize, Serialize};
use std::{
    collections::BTreeMap,
    fs,
    io::Write,
    path::{Path, PathBuf},
};

/// Same field names and precision as TrackStateStore.exportSnapshot.
#[derive(Serialize, Deserialize, Debug, Clone, PartialEq, Eq)]
pub struct Position {
    pub listened: bool,
    pub position_ms: u64,
    pub last_played_at: u64,
}
#[derive(Serialize, Deserialize, Clone, PartialEq, Eq)]
struct Update {
    version: u8,
    item: [u8; 32],
    counter: u64,
    author: [u8; 32],
    value: Position,
}
impl Update {
    fn order(&self) -> (u64, u64, [u8; 32]) {
        (self.counter, self.value.last_played_at, self.author)
    }
}

pub struct Library {
    path: PathBuf,
    catalog: BTreeMap<[u8; 32], String>,
    records: Vec<Update>,
}
impl Library {
    pub fn open(dir: &Path, catalog: BTreeMap<[u8; 32], String>) -> Result<Self> {
        let path = dir.join("bookmarks.json");
        let records = if path.try_exists()? {
            serde_json::from_slice(&fs::read(&path)?)?
        } else {
            Vec::new()
        };
        Ok(Self {
            path,
            catalog,
            records,
        })
    }
    pub fn get(&self, item: [u8; 32]) -> Option<&Position> {
        self.records
            .iter()
            .find(|v| v.item == item)
            .map(|v| &v.value)
    }
    fn merge(&mut self, u: Update) -> Result<()> {
        ensure!(
            u.version == 1
                && u.counter > 0
                && u.counter < u64::MAX
                && u.value.position_ms / 1000 <= u32::MAX.into(),
            "unsupported progress"
        );
        let mut records = self.records.clone();
        if let Some(old) = records.iter_mut().find(|old| old.item == u.item) {
            ensure!(
                u.order() != old.order() || *old == u,
                "conflicting revision"
            );
            if u.order() <= old.order() {
                return Ok(());
            }
            *old = u;
        } else {
            records.push(u);
        }
        let mut f =
            tempfile::NamedTempFile::new_in(self.path.parent().context("no data directory")?)?;
        f.write_all(&serde_json::to_vec(&records)?)?;
        f.as_file().sync_all()?;
        f.persist(&self.path)?;
        self.records = records;
        Ok(())
    }
    pub fn observe(
        &mut self,
        replica: &mut Replica,
        item: [u8; 32],
        value: Position,
    ) -> Result<()> {
        ensure!(replica.app() == App::Lytt && self.catalog.contains_key(&item));
        let counter = self
            .records
            .iter()
            .find(|x| x.item == item)
            .map_or(1, |old| old.counter + 1);
        // An intentional rewind can supersede a longer position. Counters put
        // observed edits first, then observation time and device break ties.
        let edit = Update {
            version: 1,
            item,
            counter,
            author: *replica.device().as_bytes(),
            value,
        };
        self.merge(edit.clone())?;
        replica.queue(&postcard::to_stdvec(&edit)?)?;
        Ok(())
    }
    pub async fn sync(&mut self, replica: &mut Replica) -> Result<Report> {
        ensure!(replica.app() == App::Lytt);
        replica
            .sync(|bytes| {
                let (u, tail) = postcard::take_from_bytes::<Update>(bytes)?;
                ensure!(tail.is_empty(), "invalid listening record");
                self.merge(u)
            })
            .await
    }
    /// Feed the entire resulting snapshot to the existing desktop importer.
    /// Never use apply_playback_states for a partial page or a live library.
    pub fn desktop_projection(&self, item: [u8; 32]) -> Result<Episode> {
        let db = Store::open_in_memory()?;
        let mut states = std::collections::HashMap::new();
        for (id, path) in &self.catalog {
            db.insert_device_file(path, "Test library", "Sample", 1, None)?;
            if let Some(p) = self.get(*id) {
                states.insert(
                    path.clone(),
                    (p.listened, u32::try_from(p.position_ms / 1000)?),
                );
            }
        }
        db.apply_playback_states(&states)?;
        let paths = db.episodes_with_device_path(&self.catalog[&item])?;
        db.episode(paths[0])?.context("missing episode")
    }
}

//! A private profile represents one conversation in this experiment. Each
//! device maps that same membership to a different local Skriv thread ID.
use anyhow::{Result, ensure};
use atlify_heim::{App, Replica, Report};
use serde::{Deserialize, Serialize};
use skriv_store::SkrivStore;
use std::path::Path;

#[derive(Serialize, Deserialize)]
struct Draft {
    version: u8,
    snapshot: Vec<u8>,
}

pub struct Drafts {
    store: SkrivStore,
    local_thread: i64,
}
impl Drafts {
    pub fn open(dir: &Path, local_thread: i64) -> Result<Self> {
        Ok(Self {
            store: SkrivStore::open(dir.join("drafts"))?,
            local_thread,
        })
    }
    pub fn text(&self) -> Result<String> {
        self.store.get_draft_text(self.local_thread)
    }
    pub fn edit(&self, replica: &mut Replica, text: &str, at: i64) -> Result<()> {
        ensure!(replica.app() == App::Skriv);
        if text.is_empty() {
            self.store.clear_local_draft(self.local_thread, at)?;
        } else {
            self.store.apply_local_draft(self.local_thread, text, at)?;
        }
        // The durable snapshot is a complete CRDT, including explicit clears.
        let snapshot = self.store.export_draft_snapshot(self.local_thread)?;
        replica.queue(&postcard::to_stdvec(&Draft {
            version: 1,
            snapshot,
        })?)?;
        Ok(())
    }
    pub async fn sync(&self, replica: &mut Replica, at: i64) -> Result<Report> {
        ensure!(replica.app() == App::Skriv);
        replica
            .sync(|bytes| {
                let (edit, tail) = postcard::take_from_bytes::<Draft>(bytes)?;
                ensure!(
                    edit.version == 1 && tail.is_empty() && !edit.snapshot.is_empty(),
                    "unsupported draft event"
                );
                // Validate in a throwaway store before applying to the local document.
                let sandbox = tempfile::tempdir()?;
                let trial = SkrivStore::open(sandbox.path())?;
                let (_, _, attachments, _) = trial.merge_remote_draft(1, &edit.snapshot, at)?;
                ensure!(
                    attachments.is_empty(),
                    "this preview supports text drafts only"
                );
                self.store
                    .merge_remote_draft(self.local_thread, &edit.snapshot, at)?;
                Ok(())
            })
            .await
    }
}

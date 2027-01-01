"""Check old and new catalogs independently of the sibling checkouts."""

import runpy
from pathlib import Path

assets = runpy.run_path(str(Path(__file__).resolve().parents[1] / "check-workspace.py"))["showcase_assets"]
assert assets('rawAsset("app", "docs/demo.gif")') == [("app", "docs/demo.gif")]
assert assets('mediaPair("app", "chat-1"), mediaPair("app", "chat-1")') == [
    ("web", "public/media/app/chat-1-dark.png"),
    ("web", "public/media/app/chat-1-light.png"),
]
assert len(assets('mediaPair("one", "chat"), mediaPair(\n "two", "chat",\n)')) == 4

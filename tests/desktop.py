"""Check generated defaults and monitor selection without a Wayland session."""

import runpy
import sys
import tomllib
from pathlib import Path

refresh, config = sys.argv[1:]
best_mode = runpy.run_path(refresh)["best_mode"]
settings = tomllib.loads(Path(config).read_text())
assert Path(settings["wallpaper"]["default"]["path"]).is_file()

output = {
    "current_mode": 0,
    "modes": [
        dict(width=2560, height=1440, refresh_rate=60000, is_preferred=True),
        dict(width=2560, height=1440, refresh_rate=144001, is_preferred=False),
        dict(width=1920, height=1080, refresh_rate=240000, is_preferred=False),
    ],
}
assert best_mode(output) == "2560x1440@144.001"
assert best_mode(dict(output, current_mode=1)) is None
assert best_mode(dict(output, current_mode=None)) is None
assert best_mode(dict(output, is_custom_mode=True)) is None

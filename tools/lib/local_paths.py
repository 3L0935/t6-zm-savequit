"""Host-specific paths: the environment first, then the repo's .t6paths.

.t6paths holds KEY=VALUE lines and is gitignored; .t6paths.example lists the
keys. Nothing here has a built-in default for a personal path.
"""
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def _file_values():
    path = Path(os.getenv('T6_PATHS_FILE', ROOT / '.t6paths'))
    values = {}
    if path.is_file():
        for line in path.read_text(encoding='utf-8').splitlines():
            key, sep, value = line.partition('=')
            if sep and key.strip() and not key.lstrip().startswith('#'):
                values[key.strip()] = value.strip()
    return values


def local_path(key, default=None):
    """Return the value of KEY, or default when neither source defines it."""
    value = os.getenv(key) or _file_values().get(key)
    return value if value else default


def game_zone_dir():
    """<BO2>/zone/all from T6_GAME_DATA_ROOT, or None."""
    root = local_path('T6_GAME_DATA_ROOT')
    return Path(root) / 'zone' / 'all' if root else None

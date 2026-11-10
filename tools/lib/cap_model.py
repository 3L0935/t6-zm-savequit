"""Static model of the T6Requiem 2.3 custom-script collection (64-slot cap).

The model is the loader order read from the 2.3 guest ELF and host library
(research/t6requiem-2.3-opportunities.md §2.3, LOADER §1.1, §4.2):

- pass, outer loop: ``scripts/``, ``scripts/zm/``, ``scripts/zm/<map>/``;
- root, inner loop: game root, ``raw/``, ``mods/<fs_game>/``, ``usermaps/<map>/``;
- inside one directory: file names sorted case-insensitively, ``strcmp``
  tie-break (host comparator ``libt6host.so`` ``0x1d93e8`` / ``0x1ded50``);
- one shared counter per VM: entry 65 and later are refused
  (``cmp w0,#0x3f`` at guest ``0x90e518``, message
  ``more than 64 scripts; ignoring``).

A later root that provides an already collected canonical name is skipped
(``skipped, already loaded``, guest ``0x1216a48``). Whether such a skip spends
a slot is not established; the model does not count it and reports every such
duplicate, so a listing that has none is not affected by the question.

Zone scripts (ScriptParseTrees under ``scripts/`` inside a map's or a mod's FF)
also take slots and are invisible in a directory listing. ``zone_scripts``
lets a caller add them per pass; the default is none, and the result says so.

Input is a listing of paths relative to the game root, one per line, as printed
by ``find scripts raw mods usermaps -iname '*.gsc'`` run from that root (a
leading ``./`` and a leading sha256 column are accepted).
"""
from dataclasses import dataclass, field

CAP = 64
PASSES = ('scripts/', 'scripts/zm/', 'scripts/zm/{map}/')


@dataclass(frozen=True)
class Entry:
    path: str      # relative to the game root
    root: str      # 'game', 'raw', 'mods', 'usermaps'
    pass_dir: str  # 'scripts/', 'scripts/zm/', 'scripts/zm/<map>/'
    canonical: str # pass_dir + lowercase stem, as the loader logs it


@dataclass
class Budget:
    map: str
    fs_game: str
    loaded: list = field(default_factory=list)    # Entry, in slot order
    refused: list = field(default_factory=list)   # Entry beyond the cap
    skipped: list = field(default_factory=list)   # (Entry, Entry already loaded)
    zone_scripts: dict = field(default_factory=dict)

    @property
    def demanded(self):
        return len(self.loaded) + len(self.refused)

    @property
    def margin(self):
        return CAP - self.demanded

    def count(self, predicate):
        return sum(1 for e in self.loaded + self.refused if predicate(e))


def parse_listing(text):
    """Paths of a listing; accepts `sha256  path` lines and `./` prefixes."""
    paths = []
    for line in text.splitlines():
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        parts = line.split()
        path = parts[-1]
        if path.startswith('./'):
            path = path[2:]
        paths.append(path)
    return paths


def roots(fs_game, mapname):
    """(label, prefix) in loader order. `fs_game` is e.g. 'mods/DLC5' or ''."""
    out = [('game', ''), ('raw', 'raw/')]
    if fs_game:
        out.append(('mods', fs_game.rstrip('/') + '/'))
    out.append(('usermaps', 'usermaps/' + mapname + '/'))
    return out


def sort_key(name):
    return (name.lower(), name.encode())


def collect(paths, mapname, fs_game='', zone_scripts=None):
    """Run the collection over a listing and return a Budget."""
    budget = Budget(map=mapname, fs_game=fs_game, zone_scripts=dict(zone_scripts or {}))
    present = set(paths)
    seen = {}
    taken = 0
    for pattern in PASSES:
        pass_dir = pattern.format(map=mapname)
        for label, prefix in roots(fs_game, mapname):
            directory = prefix + pass_dir
            names = sorted((p[len(directory):] for p in present
                            if p.startswith(directory) and '/' not in p[len(directory):]
                            and p.lower().endswith('.gsc')), key=sort_key)
            for name in names:
                entry = Entry(directory + name, label, pass_dir,
                              pass_dir + name[:-4].lower())
                if entry.canonical in seen:
                    budget.skipped.append((entry, seen[entry.canonical]))
                    continue
                if taken >= CAP:
                    budget.refused.append(entry)
                    continue
                seen[entry.canonical] = entry
                budget.loaded.append(entry)
                taken += 1
        for index in range(budget.zone_scripts.get(pass_dir, 0)):
            entry = Entry(f'<zone script {index + 1} of {pass_dir}>', 'zone', pass_dir,
                          f'{pass_dir}<zone {index + 1}>')
            if taken >= CAP:
                budget.refused.append(entry)
            else:
                budget.loaded.append(entry)
                taken += 1
    return budget


def replace_ours(paths, ours, release):
    """The listing after an upgrade: drop every path `ours(path)` claims, add `release`."""
    kept = [p for p in paths if not ours(p)]
    return kept + [p for p in release if p not in kept]


def table(budget, ours):
    """Per pass × root counts, ours vs third party, as printable rows."""
    rows = []
    cells = {}
    for e in budget.loaded + budget.refused:
        key = (e.pass_dir, e.root)
        mine, theirs = cells.get(key, (0, 0))
        cells[key] = (mine + 1, theirs) if ours(e.path) else (mine, theirs + 1)
    for pattern in PASSES:
        pass_dir = pattern.format(map=budget.map)
        for label, _ in roots(budget.fs_game, budget.map) + [('zone', '')]:
            if (pass_dir, label) in cells:
                mine, theirs = cells[(pass_dir, label)]
                rows.append((pass_dir, label, mine, theirs))
    return rows

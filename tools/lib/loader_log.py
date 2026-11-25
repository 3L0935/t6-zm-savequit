"""Read what the T6Requiem custom-script loader logged, for any port version.

The loader writes one block per VM and per map launch (guest strings, 2.3 and
2.4.1, research/t6requiem-2.4.1-delta.md §2):

- ``[mods] N autoexec script(s) found for zm / <map>`` opens a block
  (``[mods/csc]`` for the client VM);
- ``[mods] loaded <path> as <canonical> (main yes|no, init yes|no)``;
- ``[mods] N of M script(s) loaded`` closes it (2.4 and later only);
- refusals: 2.3 ``more than 64 scripts; ignoring <path>``; 2.4+
  ``ERROR: no room for script N (ceiling C, or out of memory); NOT loaded:
  <path>`` and ``<path>: <reason>`` (skipped duplicate, unreadable, GSC
  source, failed compile).

Runtime errors (2.4+): ``WARNING: <vm> script error in <file>::<fn> +<off>:
<message>``.

The 2.3 loader refuses during the collection, before it logs the ``found``
line: a refusal seen while no block is open waits for the next block of its VM.

Port detection reads the loader's own wording, never a version number: the
2.3 cap message, or a 2.4-only line (ceiling message, script file cache,
script-only mod, shared Survival). Both ``found`` and ``N of M`` lines exist
in 2.3 and 2.4 and prove nothing.
"""
from dataclasses import dataclass, field
import re
from typing import Optional

PREFIX = r'\[(?P<vm>mods|mods/csc)\]'
FOUND = re.compile(PREFIX + r' (?P<n>\d+) autoexec script\(s\) found for (?P<mode>\w+) / (?P<map>\S+)')
LOADED = re.compile(PREFIX + r' loaded (?P<path>\S+) as (?P<canonical>\S+) '
                    r'\(main (?P<main>yes|no), init (?P<init>yes|no)\)')
SUMMARY = re.compile(PREFIX + r' (?P<loaded>\d+) of (?P<total>\d+) script\(s\) loaded')
CAP_23 = re.compile(PREFIX + r' more than (?P<cap>\d+) scripts; ignoring (?P<path>\S+)')
NO_ROOM = re.compile(PREFIX + r' ERROR: no room for script (?P<n>\d+) \(ceiling (?P<cap>\d+), '
                     r'or out of memory\); NOT loaded: (?P<path>\S+)')
REASON = re.compile(PREFIX + r' (?P<path>\S+\.(?:gsc|csc)): (?P<reason>(?:NOT loaded|skipped, |could not read|'
                    r'this is GSC source|GSC source that did not compile).*)$')
# Lines only the 2.4+ loader writes (absent from the 2.3 inventory,
# research/t6requiem-2.4-delta.md findings 3-4).
MARKERS_24 = ('[mods] script file cache:', '[mods] script-only mod ', "using Requiem's shared Survival")
SCRIPT_ERROR = re.compile(r'WARNING: (?P<vm>\w+) script error in (?P<file>[\w/]+)::(?P<function>\w+) '
                          r'\+(?P<offset>\d+): (?P<message>.*)$')


def game_path(log_path):
    """``C:\\t6zm\\mods\\DLC5\\scripts\\zm\\x.gsc`` -> ``mods/DLC5/scripts/zm/x.gsc``."""
    if 'C:\\t6zm\\' in log_path:
        log_path = log_path.split('C:\\t6zm\\', 1)[1]
    return log_path.replace('\\', '/')


@dataclass
class Loaded:
    path: str
    canonical: str
    main: bool
    init: bool


@dataclass
class Session:
    vm: str               # 'server' or 'client'
    mode: str
    map: str
    found: int
    line: int             # 1-based line of the opening line
    loaded: list = field(default_factory=list)
    refused: list = field(default_factory=list)   # (path, reason)
    summary: Optional[tuple] = None               # (loaded, total) when logged
    cap: Optional[int] = None                     # cap printed by a refusal

    @property
    def complete(self):
        return not self.refused and len(self.loaded) == self.found


@dataclass
class ScriptError:
    vm: str
    file: str
    function: str
    offset: int
    message: str
    line: int


@dataclass
class Log:
    sessions: list = field(default_factory=list)
    errors: list = field(default_factory=list)
    port: Optional[str] = None  # '2.3', '2.4' or None when the log cannot tell


def parse(text):
    log = Log()
    current = {}
    pending = {}
    markers = set()
    for number, line in enumerate(text.splitlines(), 1):
        if any(marker in line for marker in MARKERS_24):
            markers.add('2.4')
        m = SCRIPT_ERROR.search(line)
        if m:
            log.errors.append(ScriptError(m['vm'], m['file'], m['function'], int(m['offset']),
                                          m['message'], number))
            continue
        m = FOUND.search(line)
        if m:
            vm = 'client' if m['vm'] == 'mods/csc' else 'server'
            current[m['vm']] = Session(vm, m['mode'], m['map'], int(m['n']), number)
            waiting = pending.pop(m['vm'], None)
            if waiting is not None:
                current[m['vm']].refused.extend(waiting.refused)
                current[m['vm']].cap = waiting.cap
            log.sessions.append(current[m['vm']])
            continue
        m = (LOADED.search(line) or SUMMARY.search(line) or CAP_23.search(line)
             or NO_ROOM.search(line) or REASON.search(line))
        if not m:
            continue
        session = current.get(m['vm'])
        if m.re is CAP_23:
            markers.add('2.3')
        elif m.re is NO_ROOM:
            markers.add('2.4')
        if session is None:
            if m.re in (LOADED, SUMMARY):
                continue
            # A refusal before the block opens (2.3 collection order).
            session = pending.setdefault(m['vm'], Session('', '', '', 0, number))
        if m.re is LOADED:
            session.loaded.append(Loaded(game_path(m['path']), m['canonical'],
                                         m['main'] == 'yes', m['init'] == 'yes'))
        elif m.re is SUMMARY:
            session.summary = (int(m['loaded']), int(m['total']))
            current[m['vm']] = None
        elif m.re is CAP_23:
            session.refused.append((game_path(m['path']), f"more than {m['cap']} scripts"))
            session.cap = int(m['cap'])
        elif m.re is NO_ROOM:
            session.refused.append((game_path(m['path']), f"no room (ceiling {m['cap']})"))
            session.cap = int(m['cap'])
        else:
            session.refused.append((game_path(m['path']), m['reason'].strip()))
    if len(markers) == 1:
        log.port = markers.pop()
    return log

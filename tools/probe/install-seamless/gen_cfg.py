#!/usr/bin/env python3
"""Render the drop-in declaration file of the install-seamless probe.

The probe asks one question: can a file the drop-in places in `players/` plus a
single `cmdexec("exec <name>")` from GSC declare archived dvars on the port,
without anyone editing `players/config_zm.cfg`? The file declares exactly as
many keys as the production pool (`savequit_contract.install_declarations()`),
under probe-only names, so the run also measures an exec of that size.

    gen_cfg.py            write players/t6sq_dp.cfg next to this script
    gen_cfg.py --check    exit 1 when the committed file differs

The readiness key goes last with the pending value "d": the engine executes a
config file line by line (Cmd_ExecFromDisk -> Cbuf_ExecuteBufferInternal, guest
2.3 0x655974), so seeing "d" proves every earlier line ran. The file carries no
comment line: only `seta` commands, so nothing depends on how the port's
tokenizer treats `//` in an exec'd file.
"""
import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
TOOLS = HERE.parent.parent
sys.path.insert(0, str(TOOLS))

from lib import savequit_contract  # noqa: E402

CFG = HERE / 'players' / 't6sq_dp.cfg'
EXEC_NAME = 't6sq_dp'
PREFIX = 'sq_dp_'
READY_KEY = PREFIX + 'ready'
PENDING = 'd'
# Result keys the GSC writes; declared like the pool so they persist too.
RESULT_KEYS = tuple(PREFIX + name for name in ('exec_ms', 'phase', 'verdict', 'biglen'))
# Deliberately NOT declared: proves setdvar on an unknown name is not archived
# (GScr_SetDvar 0x79dc98 -> _Dvar_RegisterString flags 0x4000, guest 2.3).
VOLATILE_KEY = PREFIX + 'mem'


def pool_size():
    return len(savequit_contract.install_declarations())


def pool_key(index):
    return '%sk%03d' % (PREFIX, index)


def pool_keys():
    return [pool_key(i) for i in range(pool_size())]


def declared_keys():
    return pool_keys() + list(RESULT_KEYS) + [READY_KEY]


def render():
    lines = []
    for key in pool_keys() + list(RESULT_KEYS):
        lines.append('seta %s ""' % key)
    lines.append('seta %s "%s"' % (READY_KEY, PENDING))
    return ('\n'.join(lines) + '\n').encode('ascii')


def main():
    parser = argparse.ArgumentParser(description='Render the install-seamless probe cfg.')
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    data = render()
    if args.check:
        current = CFG.read_bytes() if CFG.exists() else None
        if current != data:
            print('%s is stale: run %s' % (CFG, Path(__file__).name))
            return 1
        print('%s up to date (%d keys)' % (CFG.name, len(declared_keys())))
        return 0
    CFG.parent.mkdir(parents=True, exist_ok=True)
    CFG.write_bytes(data)
    print('wrote %s (%d keys, %d bytes)' % (CFG, len(declared_keys()), len(data)))
    return 0


if __name__ == '__main__':
    sys.exit(main())

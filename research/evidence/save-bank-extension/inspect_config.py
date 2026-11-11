#!/usr/bin/env python3
"""Read-only audit of a pulled players/config_zm.cfg for the save bank.

Usage:
  adb -s <device> pull /storage/emulated/0/Emu/pluto_t6_full_game/players/config_zm.cfg cfg
  research/evidence/save-bank-extension/inspect_config.py cfg

Reports, without writing anything:
  1. the declared sq_slot* pool (slots, chunk indexes, non-empty values);
  2. the longest values in the whole file, and the t6sq_cap* probe residue;
  3. every live slot decoded with the legacy layout (JSON [gen, hex] chunks,
     stride 8) and its SHA-256 checked against the marker digest;
  4. the same payloads re-laid out with the proposed layout 2
     ("<generation>:" + raw slice, base64url, 752-byte slices) to compare
     chunk counts and stored characters on real saves.
"""
import base64
import hashlib
import json
import math
import re
import sys

LEGACY_STRIDE = 8          # chunks() in mod/_savequit_store.gsc:4
LEGACY_CHUNK = 256         # payload bytes per legacy chunk (store.gsc:349,393)
NEW_CHUNK = 752            # proposed layout-2 slice
ENGINE_VALUE_MAX = 1023    # CleanDvarValue copy bound (guest 0x6428a4, PC 0x83cf3a)


def b64d(token):
    return base64.urlsafe_b64decode(token + '=' * (-len(token) % 4)).decode('ascii')


def b64e(text):
    return base64.urlsafe_b64encode(text.encode('ascii')).decode().rstrip('=')


def main(path):
    raw = open(path, 'rb').read()
    text = raw.decode('latin-1')
    print(f'file: {path}  bytes={len(raw)}  sha256={hashlib.sha256(raw).hexdigest()}')
    rows = re.findall(r'^seta (\S+) "([^"\n]*)"', text, re.M)
    print(f'seta lines: {len(rows)}; longest line: {max(len(l) for l in text.splitlines())} chars')

    values = dict(rows)
    pool = {k: v for k, v in values.items() if k.startswith('sq_slot')}
    chunks = {k: v for k, v in pool.items() if re.fullmatch(r'sq_slot\d\d_c\d+', k)}
    slots = sorted({k[7:9] for k in pool})
    idx = sorted({int(k.rsplit('_c', 1)[1]) for k in chunks})
    print(f'sq_slot keys: {len(pool)} ({len(slots)} slots, chunk index c{idx[0]}..c{idx[-1]}), '
          f'chunk keys: {len(chunks)}, non-empty chunk values: {sum(1 for v in chunks.values() if v)}')
    print(f'longest sq_slot value: {max(len(v) for v in pool.values())} chars')

    print('\ntop 5 values in the whole file:')
    for k, v in sorted(values.items(), key=lambda kv: -len(kv[1]))[:5]:
        print(f'  {k}: {len(v)} chars')
    print('\nt6sq_cap* probe residue (probe wrote sq_rep(n) = exactly n chars):')
    for k in ('t6sq_cap512', 't6sq_cap1024', 't6sq_cap2048', 't6sq_cap4096', 't6sq_cap8192'):
        if k in values:
            v = values[k]
            print(f'  {k}: {len(v)} chars, alphabet {sorted(set(v))}')

    print('\nlive slots, legacy layout, digest check, and layout-2 projection:')
    print('  slot ver bank count payload digest | L1 chunks L1 stored | L2 chunks L2 stored L2 max token')
    for s in slots:
        ident = values.get(f'sq_slot{s}_id', '')
        if not ident:
            continue
        head = json.loads(b64d(values[f'sq_slot{s}_gen']))
        bank, count, gen = head['bank'], head['count'], head['generation']
        payload = ''
        stored = 0
        for i in range(LEGACY_STRIDE):
            tok = values[f'sq_slot{s}_c{bank * LEGACY_STRIDE + i}']
            stored += len(tok)
            if i < count:
                g, hx = json.loads(b64d(tok))
                assert g == gen, 'mixed generation'
                payload += bytes.fromhex(hx).decode('ascii')
        ok = hashlib.sha256(payload.encode('ascii')).hexdigest() == head['digest']
        n2 = math.ceil(len(payload) / NEW_CHUNK)
        toks = [b64e(f'{gen}:' + payload[i * NEW_CHUNK:(i + 1) * NEW_CHUNK]) for i in range(n2)]
        print(f'  {s}  v{head["version"]}  {bank}    {count}     {len(payload):5d}  {"OK" if ok else "BAD"}   |'
              f'    {count}       {stored:5d}    |    {n2}       {sum(map(len, toks)):5d}       {max(map(len, toks))}')

    print('\nlayout-2 worst-case token (generation 2147483647, full 752-byte slice):',
          len(b64e('2147483647:' + 'x' * NEW_CHUNK)), f'chars (engine keeps {ENGINE_VALUE_MAX})')
    print('legacy worst-case token (generation 2147483647, full 256-byte slice):',
          len(b64e(json.dumps([2147483647, 'ab' * LEGACY_CHUNK], separators=(',', ':')))), 'chars')


if __name__ == '__main__':
    main(sys.argv[1])

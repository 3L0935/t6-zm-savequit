#!/usr/bin/env python3
"""Offline operation counts for research/perf-audit.md.

Runs the real mod/ GSC through tools/lib/gsc_offline.js with the counting
preload next to this file. Writes results.json next to this file. Read-only
against mod/ and tests. Counts are script operations in the offline oracle,
NOT device timings.
"""
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / 'tools/lib'))
from gsc_testkit import expected_capture, world  # noqa: E402

KEYS = ['getsubstr', 'spawnstruct', 'getdvar', 'setdvar', 'settext', 'newclienthudelem', 'getplayers']
FOCUS = ['codec__serialize', 'codec__validate', 'codec__deserialize', 'codec__fingerprint',
         'json__encode', 'json__parse', 'json__ord', 'bytes__sha256', 'bytes__hex', 'bytes__unhex', 'bytes__b64',
         'bytes__unb64', 'store__raw', 'store__marker', 'store__json', 'store__next_order', 'store__allocate',
         'store__locate', 'store__plan', 'store__apply', 'store__read_slot', 'store__rebuild',
         'index__scan', 'listing__saves', 'schema__fields', 'capture__capture_state', 'core__independent_snapshot',
         'integration__refresh_launch', 'registry__select', 'adapters__capture', 'integration__has_readable_save']


TRANSIT_DOOR_LABELS = ['auto2279', 'auto2279', 'auto2278', 'auto2278', 'auto2389', 'busstop_doors', 'pow_door_rr',
                       'auto2434', 'auto2434', 'pf30_auto2282', 'pf30_auto2282', 'pf30_auto2174', 'pf30_auto2174',
                       'pf30_auto2433', 'pf1766_auto2352', 'pf1766_auto2353', 'pf1766_auto2357', 'pf1766_auto2358',
                       'pf1766_auto2158', 'pf1766_auto2355', 'lab_secret_hatch', 'pf1766_auto2356']


def door_ids(n):
    # 22 TranZit door triggers (research/stock-maps.md "zm_transit: 22 triggers");
    # origins are synthetic but of TranZit magnitude, encoded label@x_y_z (x100).
    return ['%s@%d_%d_%d' % (TRANSIT_DOOR_LABELS[i % 22], -683500 + 13537 * i, 505800 - 41711 * i, -1400 + 37 * i)
            for i in range(n)]


def heavy_state(doors=22):
    """Late TranZit run: every door trigger open, 4 perks, 3 weapons."""
    s = expected_capture()
    s['doors'] = door_ids(doors)
    s['perks'] = ['specialty_armorvest', 'specialty_fastreload', 'specialty_quickrevive', 'specialty_rof']
    s['weapons'][2] = {'id': 'galil_upgraded_zm', 'clip': 35, 'reserve': 490, 'upgrade': 1}
    s['craftables'] = {'turbine': True, 'jetgun_zm': True, 'riotshield_zm': True, 'powerswitch': True, 'pap': True}
    return s


TRANSIT_STUBS = [  # zm_transit_buildables.gsc:153-232, 12 buildable_trigger_think registrations
    ('sq_common', 'none', []), ('busladder', 'complete', ['veh_t6_civ_bus_zombie_ladder']),
    ('bushatch', 'complete', ['veh_t6_civ_bus_zombie_roof_hatch']), ('dinerhatch', 'none', []),
    ('cattlecatcher', 'partial', ['veh_t6_civ_bus_zombie_cow_catcher']),
    ('pap', 'complete', ['p6_zm_buildable_pap_body', 'p6_zm_buildable_pap_table', 'p6_zm_buildable_battery']),
    ('riotshield_zm', 'complete', ['t6_wpn_zmb_shield_dolly', 't6_wpn_zmb_shield_door']),
    ('powerswitch', 'complete', ['p6_zm_buildable_pswitch_body', 'p6_zm_buildable_pswitch_hand', 'p6_zm_buildable_pswitch_lever']),
    ('turbine', 'complete', ['p6_zm_buildable_turbine_fan', 'p6_zm_buildable_turbine_mannequin', 'p6_zm_buildable_turbine_rudder']),
    ('turret', 'partial', ['p6_zm_buildable_turret_mower']),
    ('electric_trap', 'none', []),
    ('jetgun_zm', 'complete', ['p6_zm_buildable_jetgun_engine', 'p6_zm_buildable_jetgun_guages',
                               'p6_zm_buildable_jetgun_handles', 'p6_zm_buildable_jetgun_wires'])]


def transit_late_state():
    """heavy_state() plus the 12 TranZit bench rows and one deployed turbine (ESTIMATION)."""
    s = heavy_state()
    s['buildables'] = {'tables': [{'id': '%s@%d_%d_%d' % (name, -6123 + 79 * i, 412 - 33 * i, -61 + i),
                                   'state': state, 'counts': {m: 1 for m in models}}
                                  for i, (name, state, models) in enumerate(TRANSIT_STUBS)], 'carried': []}
    s['deployed'] = {'items': [{'equipment': 'equip_turbine_zm', 'owner': '2', 'zone': 'zone_pri',
                                'origin': [-6851.25, 5058.5, -14.875], 'angles': [0, 87.5, 0], 'parent': 'world'}]}
    return s


def variant(state, asset, location):
    s = json.loads(json.dumps(state))
    s['map'] = asset
    s['launch'] = {'asset': asset, 'mode': 'zclassic', 'location': location}
    return s


class Runner:
    def __init__(self):
        self.p = subprocess.Popen(['node', '-r', str(HERE / 'count_preload.js'), str(ROOT / 'tools/lib/gsc_offline.js')],
                                  stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, cwd=ROOT)

    def run(self, **req):
        self.p.stdin.write(json.dumps(req) + '\n')
        self.p.stdin.flush()
        line = self.p.stdout.readline()
        if not line:
            raise SystemExit('runner died on ' + req['op'])
        return json.loads(line)

    def close(self):
        self.p.stdin.close()
        self.p.wait(timeout=30)


def summary(perf):
    out = {'js_ms': perf.get('js_ms'),
           'builtin': {k: perf['builtin'].get(k, 0) for k in KEYS},
           'mod_calls': sum(perf['functions'].values()),
           'inclusive': {}}
    for f in FOCUS:
        row = perf['inclusive'].get(f)
        if row:
            out['inclusive'][f] = {k: row.get(k, 0) for k in ['__calls'] + KEYS if row.get(k, 0)}
    return out


def main():
    r = Runner()
    results = {}
    light, heavy = expected_capture(), heavy_state()
    # Payload sizes through the real codec.
    for name, st in (('light', light), ('heavy', heavy)):
        payload = r.run(op='codec', state=st)['result']
        results['payload_' + name] = {'bytes': len(payload), 'chunks': (len(payload) + 255) // 256}

    sizes = []
    for n in range(0, 41, 2):
        sizes.append([n, len(r.run(op='codec', state=heavy_state(n))['result'] or '')])
    results['payload_vs_doors'] = sizes
    late = r.run(op='codec', state=transit_late_state())
    results['payload_transit_late'] = {'bytes': len(late['result'] or ''), 'error': late['error'],
                                       'capacity': 2048}
    for n in (0, 4, 8, 12, 16, 22):
        st = transit_late_state(); st['doors'] = door_ids(n)
        out = r.run(op='codec', state=st)
        results.setdefault('payload_transit_late_vs_doors', []).append([n, len(out['result'] or ''), out['error']])

    # Capture path (TranZit-shaped world) and capture_write.
    cap = r.run(op='capture', world=world())
    results['capture_state'] = summary(cap['__perf'])
    cw = r.run(op='capture_write', world=world())
    results['capture_write'] = summary(cw['__perf'])
    results['capture_write']['setdvar_rows'] = len([w for w in cw['writes'] if w[0].startswith('sq_slot')])
    results['capture_write']['stored_chars'] = sum(len(w[1]) for w in cw['writes'] if w[0].startswith('sq_slot'))

    # Store write: empty store, then same slot again (bank flip), light and heavy.
    for name, st in (('light', light), ('heavy', heavy)):
        seq = r.run(op='sequence', actions=[{'op': 'write', 'state': st}], keys={})
        results['write_first_' + name] = summary(seq['__perf'])
        rows = [w for w in seq['writes'] if w[0].startswith('sq_slot')]
        results['write_first_' + name].update(setdvar_rows=len(rows), stored_chars=sum(len(w[1]) for w in rows))
        keys = seq['keys']
        seq2 = r.run(op='sequence', actions=[{'op': 'write', 'state': st}], keys=keys)
        results['write_again_' + name] = summary(seq2['__perf'])
        rows = [w for w in seq2['writes'] if w[0].startswith('sq_slot')]
        results['write_again_' + name].update(setdvar_rows=len(rows), stored_chars=sum(len(w[1]) for w in rows))
        rd = r.run(op='sequence', actions=[{'op': 'read', 'map': '10_zm_transit_8_zclassic_7_transit'}], keys=seq2['keys'])
        results['read_' + name] = summary(rd['__perf'])
        rr = r.run(op='sequence', actions=[{'op': 'index'}], keys=seq2['keys'])
        results['index_scan_1save_' + name] = summary(rr['__perf'])

    # Full store: 16 heavy saves on distinct identities.
    keys = {}
    for i in range(16):
        st = variant(heavy, 'zm_m%02d' % i, 'loc%02d' % i)
        keys = r.run(op='sequence', actions=[{'op': 'write', 'state': st}], keys=keys)['keys']
    full = keys
    results['index_scan_16'] = summary(r.run(op='sequence', actions=[{'op': 'index'}], keys=full)['__perf'])
    seq = r.run(op='sequence', actions=[{'op': 'write', 'state': variant(heavy, 'zm_m03', 'loc03')}], keys=full)
    results['write_again_full_store'] = summary(seq['__perf'])
    seq = r.run(op='sequence', actions=[{'op': 'write', 'state': variant(heavy, 'zm_new', 'locnew')}], keys=full)
    results['write_evict_full_store'] = summary(seq['__perf'])
    rows = [w for w in seq['writes'] if w[0].startswith('sq_slot')]
    results['write_evict_full_store'].update(setdvar_rows=len(rows))
    results['read_full_store_slot15'] = summary(r.run(op='sequence', actions=[{'op': 'read', 'map': '6_zm_m15_8_zclassic_5_loc15'}], keys=full)['__perf'])

    # Codec pieces alone.
    results['serialize_heavy'] = summary(r.run(op='codec', state=heavy)['__perf'])
    payload = r.run(op='codec', state=heavy)['result']
    results['deserialize_heavy'] = summary(r.run(op='deserialize', payload=payload)['__perf'])
    results['sha256_2048'] = summary(r.run(op='hash', text='a' * 2048)['__perf'])
    results['sha256_heavy_payload'] = summary(r.run(op='hash', text=payload)['__perf'])

    # Per-tick and gate paths with the perf ops.
    results['tick'] = {k: summary(v) for k, v in r.run(op='perf_tick')['phases'].items()}
    gate1 = r.run(op='perf_gate', seed=[variant(heavy, 'zm_transit', 'transit')])
    results['gate_1save'] = {k: summary(v) for k, v in gate1['phases'].items()}
    seed = [variant(heavy, 'zm_m%02d' % i, 'loc%02d' % i) for i in range(15)] + [variant(heavy, 'zm_transit', 'transit')]
    gate16 = r.run(op='perf_gate', seed=seed)
    results['gate_16saves'] = {k: summary(v) for k, v in gate16['phases'].items()}
    results['snapshot_heavy'] = {k: summary(v) for k, v in r.run(op='perf_snapshot', state=heavy)['phases'].items()}
    prim = r.run(op='perf_primitives')
    results['primitives'] = {k: summary(v) for k, v in prim['phases'].items()}

    # Config footprint: the port rewrites every archived dvar when one is dirty
    # (research/android-port.md: CL_WriteUserConfigIfModified -> Dvar_WriteVariables).
    def footprint(keyset):
        sq = {k: v for k, v in keyset.items() if k.startswith('sq_slot')}
        return {'sq_slot_keys_nonempty': sum(1 for v in sq.values() if v),
                'sq_slot_value_chars': sum(len(v) for v in sq.values()),
                'seta_lines_bytes_estimate': sum(len('seta %s "%s"\n' % (k, v)) for k, v in sq.items())}
    one = r.run(op='sequence', actions=[{'op': 'write', 'state': heavy}, {'op': 'write', 'state': heavy}], keys={})['keys']
    results['config_one_heavy_save_two_banks'] = footprint(one)
    results['config_16_heavy_saves_one_bank'] = footprint(full)
    flipped = full
    for i in range(16):
        flipped = r.run(op='sequence', actions=[{'op': 'write', 'state': variant(heavy, 'zm_m%02d' % i, 'loc%02d' % i)}], keys=flipped)['keys']
    results['config_16_heavy_saves_two_banks'] = footprint(flipped)
    r.close()
    (HERE / 'results.json').write_text(json.dumps(results, indent=1, sort_keys=True) + '\n')
    print(json.dumps({k: (v.get('builtin', v) if isinstance(v, dict) and 'builtin' in v else v) for k, v in results.items()}, indent=0)[:6000])


if __name__ == '__main__':
    main()

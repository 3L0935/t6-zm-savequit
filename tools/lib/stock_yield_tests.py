"""The mod's windows yield to the stock invulnerable sequences, executed offline.

Design: research/gate-release-stock-yield.md (task t_96e2f263), §3.3 and §5;
elo's decisions of 2026-11-11: the window's end slides while a tight per-map
predicate holds, capped at +15 s; Die Rise guarded now; Moon has no guard; the
Mob fake-death sub-phase and electric chair stay overridden.

Every scenario runs through the real seams (sq_map_start_hold for S1, the
boundary begin/write for S3, sq_gate_release_tick on every 50 ms entry tick,
the HUD tick after it) via tools/lib/gsc_offline.js. The harness only sets
the stock state a sequence would set (player fields, level.flag, a stock
disableinvulnerability() without a down); it never writes a window field.

Each check returns its violations, so a test asserts there are none and the
mutation suite asserts the same check finds some once its guard is broken
(SQ_OFFLINE_MUTATION, one fragment of mod/_savequit_stock_yield.gsc each).

What this cannot prove: the field values on a real device, the span
durations, and whether invulnerability blocks the damage callback (report §6,
U1); those are the report's three next experiments.
"""
import unittest

from hud_status_tests import GONE, LATER, RESUME_END, SAVE_END, bare, save_at, tick, window_run

# The windows each scenario runs in, with their bound relative to the gate's
# return (the `mark`). S3 is opened by a save one second after S1 closed.
SAVE_AT = RESUME_END + 1000
BOUNDS = {'S1': RESUME_END, 'S3': SAVE_AT + SAVE_END}
WINDOWS = tuple(BOUNDS)
STEP = 50
# elo, 2026-11-11.
CAP = 15000

# Every guard field of the report, all set: the stock state no map can show,
# used where nothing may slide.
EVERY_FIELD = {'afterlife_revived': 1, 'on_a_plane': 1, 'afterlife': 0,
               'giant_robot_transition': 1, 'ignore_insta_kill': 1,
               'is_on_minecart': 1, 'flushed': 1, 'lander': 1}
EVERY_FLAG = {'time_bomb_restore_active': 1, 'time_bomb_restore_done': 0}

# One predicate held true per guarded map (the stuck-guard scenario).
HELD = {
    'zm_buried': {'flags': {'time_bomb_restore_active': 1, 'time_bomb_restore_done': 0}},
    'zm_prison': {'fields': {'afterlife_revived': 1}},
    'zm_tomb': {'fields': {'giant_robot_transition': 1}},
    'zm_highrise': {'fields': {'ignore_insta_kill': 1}},
    'zm_temple': {'fields': {'is_on_minecart': 1}},
    'zm_cosmodrome': {'fields': {'lander': 1}},
}


def run(map_key, window, events, until, mutation=None):
    """S1 or S3 on `map_key`; one entry tick every 50 ms from one tick before
    the bound to `until` ms past it, plus one at each event. `events` maps a
    time relative to the bound to the tick's stock state (fields, flags,
    stock_disable, laststand). Returns {time relative to the bound: value}."""
    bound = BOUNDS[window]
    prefix = [tick(50)] if window == 'S1' else [tick(50), *save_at(SAVE_AT)]
    times = sorted(set(range(-STEP, until + 1, STEP)) | set(events))
    actions = list(prefix)
    for t in times:
        action = tick(bound + t)
        action.update(events.get(t, {}))
        actions.append(action)
    got = window_run(map_key, actions, mutation=mutation)
    return {k - bound: v for k, v in got.items() if isinstance(k, int) and k - bound >= -STEP}


def held_until(got, end, label):
    """Protected on every tick from one tick before the bound to `end` included."""
    return [f'{label}: unprotected at bound{t:+d}' for t, v in sorted(got.items())
            if t <= end and v['invulnerable'] != 1]


def released_from(got, start, label):
    """Unprotected on every tick from `start` on."""
    return [f'{label}: still protected at bound{t:+d}' for t, v in sorted(got.items())
            if t >= start and v['invulnerable'] != 0]


def slides(map_key, window, events, stock_off, released, mutation=None, until=None):
    """A stock sequence holds the player across the bound and its own disable
    lands at `stock_off`: protected up to it, released by `released`."""
    got = run(map_key, window, events, until or released + 100, mutation)
    return (held_until(got, stock_off, f'{map_key} {window}')
            + released_from(got, released, f'{map_key} {window}'))


def closes(map_key, window, state, mutation=None):
    """No predicate of this map holds: the window closes at its bound, as before."""
    got = run(map_key, window, {0: state}, 100, mutation)
    label = f'{map_key} {window}'
    return held_until(got, -STEP, label) + released_from(got, 0, label)


# --- the scenarios of report §5, one per guard ------------------------------

def t1_buried_overlay(window, mutation=None):
    # Overlay up at the bound; hide at +3000 (restore_done set, restore_active
    # cleared, _zm_weap_time_bomb.gsc:1309, :730); stock disable 2 s later.
    return slides('zm_buried', window, {
        0: {'flags': {'time_bomb_restore_active': 1, 'time_bomb_restore_done': 0}},
        3000: {'flags': {'time_bomb_restore_active': 0, 'time_bomb_restore_done': 1}},
        5000: {'stock_disable': True}}, stock_off=5000, released=5150, mutation=mutation)


def t2_buried_side_quest(window, mutation=None):
    return closes('zm_buried', window,
                  {'flags': {'time_bomb_restore_active': 1, 'time_bomb_restore_done': 1}}, mutation)


def t3_buried_idle(window, mutation=None):
    return closes('zm_buried', window,
                  {'flags': {'time_bomb_restore_active': 0, 'time_bomb_restore_done': 0}}, mutation)


def t4_prison_revive(window, mutation=None):
    # _zm_afterlife.gsc:553 then :584-586 two seconds later.
    return slides('zm_prison', window, {
        0: {'fields': {'afterlife_revived': 1, 'afterlife': 0}},
        2000: {'fields': {'afterlife_revived': None}, 'stock_disable': True}},
        stock_off=1950, released=2000, mutation=mutation)


def t5_prison_ghost(window, mutation=None):
    return closes('zm_prison', window, {'fields': {'afterlife': 1}}, mutation)


def t6_prison_plane(window, mutation=None):
    # zm_alcatraz_sq.gsc:1201 ... :1277-1278 (disable and field in one frame).
    return slides('zm_prison', window, {
        0: {'fields': {'on_a_plane': 1, 'afterlife': 0}},
        6000: {'fields': {'on_a_plane': 0}, 'stock_disable': True}},
        stock_off=5950, released=6000, mutation=mutation)


def t7_prison_final_flight(window, mutation=None):
    return closes('zm_prison', window, {'fields': {'on_a_plane': 1, 'afterlife': 1}}, mutation)


def t8_tomb_eject(window, mutation=None):
    # zm_tomb_giant_robot.gsc:1234 then :1249, no wait between.
    return slides('zm_tomb', window, {
        0: {'fields': {'giant_robot_transition': 1}},
        5000: {'fields': {'giant_robot_transition': 0}, 'stock_disable': True}},
        stock_off=4950, released=5000, mutation=mutation)


def t9_highrise_whos_who(window, mutation=None):
    # _zm_chugabud.gsc:433 disables, then wait 0.1 and the field goes (:76-77).
    return slides('zm_highrise', window, {
        0: {'fields': {'ignore_insta_kill': 1}},
        3900: {'stock_disable': True},
        4000: {'fields': {'ignore_insta_kill': None}}},
        stock_off=3900, released=4000, mutation=mutation)


def t10_temple_minecart(window, mutation=None):
    # The field drops at the unlink (zm_temple_minecart.gsc:356); the crash
    # disable lands 1.33 s later (:741, :772): the tail must cover it.
    return slides('zm_temple', window, {
        0: {'fields': {'is_on_minecart': 1}},
        3000: {'fields': {'is_on_minecart': 0}},
        4330: {'stock_disable': True}}, stock_off=4330, released=4550, mutation=mutation)


def t11_temple_flush(window, mutation=None):
    # zm_temple_pack_a_punch.gsc:817-818, same frame.
    return slides('zm_temple', window, {
        0: {'fields': {'flushed': 1}},
        3000: {'fields': {'flushed': 0}, 'stock_disable': True}},
        stock_off=2950, released=3000, mutation=mutation)


def t12_cosmodrome_lander(window, mutation=None):
    # zm_cosmodrome_lander.gsc:810 then :813, same frame.
    return slides('zm_cosmodrome', window, {
        0: {'fields': {'lander': 1}},
        6000: {'fields': {'lander': 0}, 'stock_disable': True}},
        stock_off=5950, released=6000, mutation=mutation)


def t13_moon(window, mutation=None):
    return closes('zm_moon', window, {'fields': EVERY_FIELD, 'flags': EVERY_FLAG}, mutation)


def t14_other_map(window, mutation=None):
    return closes('zm_transit', window, {'fields': EVERY_FIELD, 'flags': EVERY_FLAG}, mutation)


def t15_cap(map_key, window, mutation=None):
    """The predicate never drops: protected to one tick before bound + cap,
    released at bound + cap, and it does not come back."""
    got = run(map_key, window, {0: HELD[map_key]}, CAP + 1000, mutation)
    label = f'{map_key} {window}'
    out = held_until(got, CAP - STEP, label)
    out += [f'{label}: past the cap at bound{t:+d}: {v}' for t, v in sorted(got.items())
            if t >= CAP and bare(v) != GONE]
    return out


def t16_claim(window, mutation=None):
    """Buried (rule "enforced"): the claim follows the slide, and goes with it."""
    got = run('zm_buried', window, {
        0: {'flags': {'time_bomb_restore_active': 1, 'time_bomb_restore_done': 0}},
        3000: {'flags': {'time_bomb_restore_active': 0, 'time_bomb_restore_done': 1}},
        5000: {'stock_disable': True}}, 5300, mutation)
    out = [f'{window}: claim missing at bound{t:+d}: {v}' for t, v in sorted(got.items())
           if t <= 5000 and (v['text'], v['invulnerable']) != ('INVINCIBLE', 1)]
    out += [f'{window}: claim left at bound{t:+d}: {v}' for t, v in sorted(got.items())
            if t >= 5150 and bare(v) != GONE]
    return out


def t17_downed(window, mutation=None):
    """A down during the slide: the enforcer leaves the player as stock left him."""
    got = run('zm_cosmodrome', window, {
        0: {'fields': {'lander': 1}},
        500: {'laststand': 1, 'stock_disable': True}}, 1500, mutation)
    label = f'downed {window}'
    return held_until(got, 450, label) + released_from(got, 500, label)


def slide_cases():
    """The report's slide scenarios, T1 and T4 to T12 minus the non-slides."""
    return (t1_buried_overlay, t4_prison_revive, t6_prison_plane, t8_tomb_eject,
            t9_highrise_whos_who, t10_temple_minecart, t11_temple_flush, t12_cosmodrome_lander)


class StockYieldTests(unittest.TestCase):
    def none(self, check, *args):
        for window in WINDOWS:
            with self.subTest(window=window, args=args):
                self.assertEqual(check(*args, window), [])

    # T1-T3 Buried
    def test_buried_overlay_slides_the_bound_then_releases_after_the_tail(self):
        self.none(t1_buried_overlay)

    def test_buried_side_quest_round_does_not_slide(self):
        self.none(t2_buried_side_quest)

    def test_buried_before_any_time_bomb_does_not_slide(self):
        self.none(t3_buried_idle)

    # T4-T7 Mob of the Dead
    def test_prison_afterlife_revive_slides_the_bound(self):
        self.none(t4_prison_revive)

    def test_prison_ghost_phase_does_not_slide(self):
        self.none(t5_prison_ghost)

    def test_prison_plane_slides_the_bound(self):
        self.none(t6_prison_plane)

    def test_prison_final_flight_does_not_slide(self):
        self.none(t7_prison_final_flight)

    # T8 Origins, T9 Die Rise
    def test_tomb_robot_eject_slides_the_bound(self):
        self.none(t8_tomb_eject)

    def test_highrise_whos_who_slides_the_bound(self):
        self.none(t9_highrise_whos_who)

    # T10-T11 Shangri-La, T12 Ascension
    def test_temple_minecart_slides_through_the_crash_tail(self):
        self.none(t10_temple_minecart)

    def test_temple_flush_slides_the_bound(self):
        self.none(t11_temple_flush)

    def test_cosmodrome_lander_slides_the_bound(self):
        self.none(t12_cosmodrome_lander)

    # T13-T14 no guard
    def test_moon_releases_at_the_bound(self):
        self.none(t13_moon)

    def test_a_guard_field_on_another_map_is_ignored(self):
        self.none(t14_other_map)

    # T15 the cap, every guarded map, the predicate never dropping
    def test_a_stuck_guard_is_cut_at_the_cap(self):
        for map_key in HELD:
            self.none(t15_cap, map_key)

    # T16 the claim, T17 a down
    def test_the_claim_follows_the_slide(self):
        self.none(t16_claim)

    def test_a_downed_player_is_not_reasserted_during_the_slide(self):
        self.none(t17_downed)

    # No predicate true: today's behaviour, on every guarded map and on Moon.
    def test_without_a_true_predicate_the_window_closes_at_its_bound(self):
        for map_key in (*HELD, 'zm_moon'):
            for window in WINDOWS:
                with self.subTest(map=map_key, window=window):
                    got = run(map_key, window, {}, 100)
                    self.assertEqual(got[-STEP]['invulnerable'], 1)
                    self.assertEqual(bare(got[0]), GONE)
                    self.assertEqual(bare(got[100]), GONE)


# One fragment of mod/_savequit_stock_yield.gsc per guard (report §5, M1-M17).
FILE = '_savequit_stock_yield.gsc'
MUTATIONS = {
    'M1_buried_active': ('flag_on("time_bomb_restore_active") && ', ''),
    'M2_buried_done': (' && !flag_on("time_bomb_restore_done")', ''),
    'M3_buried_tail': ('buried_tail_ms() { return 2100; }', 'buried_tail_ms() { return 0; }'),
    'M4_prison_revived': (
        '    if (map_is(map, "zm_prison") && isdefined(p.afterlife_revived)) return 1;\n', ''),
    'M5_prison_plane': (
        '    if (map_is(map, "zm_prison") && is_one(p.on_a_plane) && !is_one(p.afterlife)) return 1;\n',
        ''),
    'M6_prison_final_flight': (' && !is_one(p.afterlife)', ''),
    'M7_prison_afterlife_broad': ('isdefined(p.afterlife_revived)', 'isdefined(p.afterlife)'),
    'M8_tomb': ('    if (map_is(map, "zm_tomb") && is_one(p.giant_robot_transition)) return 1;\n', ''),
    'M9_highrise': ('    if (map_is(map, "zm_highrise") && isdefined(p.ignore_insta_kill)) return 1;\n', ''),
    'M10_temple_minecart': ('    if (map_is(map, "zm_temple") && minecart(p, now)) return 1;\n', ''),
    'M11_temple_tail': ('minecart_tail_ms() { return 1500; }', 'minecart_tail_ms() { return 0; }'),
    'M12_temple_flush': ('    if (map_is(map, "zm_temple") && is_one(p.flushed)) return 1;\n', ''),
    'M13_cosmodrome': ('    if (map_is(map, "zm_cosmodrome") && is_one(p.lander)) return 1;\n', ''),
    'M14_map_key': ('    return map == key;\n', '    return 1;\n'),
    'M15_cap': ('    if (end > cap) end = cap;\n', ''),
    'M16_gate_slide': (
        'if (held && at_bound(level.sq_gate_protected, level.sq_gate_protected_until, now))',
        'if (0)'),
    'M17_boundary_slide': (
        'if (held && at_bound(level.sq_boundary_protected, level.sq_boundary_protected_until, now))',
        'if (0)'),
}


def mutation(case):
    old, new = MUTATIONS[case]
    return {'file': FILE, 'old': old, 'new': new}


class StockYieldMutationTests(unittest.TestCase):
    """Each broken guard must make its own scenario fail (show violations)."""

    def caught(self, case, check, *args, windows=WINDOWS):
        for window in windows:
            with self.subTest(case=case, window=window, args=args):
                self.assertTrue(check(*args, window, mutation(case)),
                                f'{case} survives {check.__name__} {window}')

    def test_every_fragment_exists_once(self):
        from hud_status_tests import ROOT
        source = (ROOT / 'mod' / FILE).read_text()
        for case, (old, _) in MUTATIONS.items():
            with self.subTest(case=case):
                self.assertEqual(source.count(old), 1)

    def test_m1_buried_without_restore_active_slides_before_any_time_bomb(self):
        self.caught('M1_buried_active', t3_buried_idle)

    def test_m2_buried_without_restore_done_slides_through_the_side_quest(self):
        self.caught('M2_buried_done', t2_buried_side_quest)

    def test_m3_buried_without_its_tail_cuts_the_stock_disable(self):
        self.caught('M3_buried_tail', t1_buried_overlay)

    def test_m4_prison_without_the_revive_clause_cuts_the_revive(self):
        self.caught('M4_prison_revived', t4_prison_revive)

    def test_m5_prison_without_the_plane_clause_cuts_the_plane(self):
        self.caught('M5_prison_plane', t6_prison_plane)

    def test_m6_prison_plane_without_the_afterlife_check_slides_the_final_flight(self):
        self.caught('M6_prison_final_flight', t7_prison_final_flight)

    def test_m7_prison_on_afterlife_slides_the_ghost_phase(self):
        self.caught('M7_prison_afterlife_broad', t5_prison_ghost)

    def test_m8_tomb_without_its_clause_cuts_the_eject(self):
        self.caught('M8_tomb', t8_tomb_eject)

    def test_m9_highrise_without_its_clause_cuts_whos_who(self):
        self.caught('M9_highrise', t9_highrise_whos_who)

    def test_m10_temple_without_the_minecart_clause_cuts_the_ride(self):
        self.caught('M10_temple_minecart', t10_temple_minecart)

    def test_m11_temple_without_the_minecart_tail_cuts_the_crash(self):
        self.caught('M11_temple_tail', t10_temple_minecart)

    def test_m12_temple_without_the_flush_clause_cuts_the_flush(self):
        self.caught('M12_temple_flush', t11_temple_flush)

    def test_m13_cosmodrome_without_its_clause_cuts_the_lander(self):
        self.caught('M13_cosmodrome', t12_cosmodrome_lander)

    def test_m14_every_clause_on_every_map_slides_moon_and_transit(self):
        self.caught('M14_map_key', t13_moon)
        self.caught('M14_map_key', t14_other_map)

    def test_m15_without_the_cap_a_stuck_guard_holds_forever(self):
        self.caught('M15_cap', t15_cap, 'zm_highrise')

    def test_m16_an_s1_release_that_ignores_busy_cuts_every_sequence(self):
        for check in slide_cases():
            self.caught('M16_gate_slide', check, windows=('S1',))
            # The other window is untouched by this guard.
            self.assertEqual(check('S3', mutation('M16_gate_slide')), [])

    def test_m17_an_s3_release_that_ignores_busy_cuts_every_sequence(self):
        for check in slide_cases():
            self.caught('M17_boundary_slide', check, windows=('S3',))
            self.assertEqual(check('S1', mutation('M17_boundary_slide')), [])


if __name__ == '__main__':
    unittest.main(verbosity=2)

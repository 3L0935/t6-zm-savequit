"""Die Rise step 2 lot 1: highrise.world capture, power and machine layout.

Executed through the real mod/*.gsc sources (gsc_offline.js). The world is
stock-shaped (research/die-rise-step2-design.md Q1/Q2/Q6): seven anchors, seven
elevator bodies, seven machines spawned unlinked at custom init, the switch
thread waiting, the _zm_power cascade. Fixture positions are not map claims; the
assertions name anchors and elevators, never coordinates.
"""
import json

from gsc_testkit import GSCRunner
from gsc_restore_tests import GSCLaunchIdentityTests, HIGHRISE_FRESH, HIGHRISE_OTHER

PERKS = list(HIGHRISE_FRESH)
KEYS = ['bldg1b', 'bldg1c', 'bldg1d', 'bldg3', 'bldg3b', 'bldg3c', 'bldg3d']
LAUNCH = {'ui_gametype': 'zclassic', 'ui_zm_mapstartlocation': 'rooftop'}
KEYSET = {'sq_ready': '1', 'mapname': 'zm_highrise'}
SWITCH = ['stock_switch_notify', 'trigger', 0]


class HighriseWorldTests(GSCRunner):
    # The Die Rise fixture is declared once, next to the step-1 tests.
    nuketown_world = GSCLaunchIdentityTests.nuketown_world
    nuketown_state = GSCLaunchIdentityTests.nuketown_state
    highrise_world = GSCLaunchIdentityTests.highrise_world
    highrise_profile = GSCLaunchIdentityTests.highrise_profile
    highrise_saved = GSCLaunchIdentityTests.highrise_saved
    highrise_transaction = GSCLaunchIdentityTests.highrise_transaction
    highrise_world_payload = GSCLaunchIdentityTests.highrise_world_payload

    def world(self, **highrise):
        value = self.highrise_world()
        value['highrise'].update(highrise)
        return value

    def saved(self, layout=None, power='off', bought=False, **changes):
        return self.highrise_saved(power=self.highrise_world_payload(layout, power, bought), **changes)

    def resume(self, saved, world=None):
        return self.highrise_transaction(saved, world if world is not None else self.world())

    def init(self, world=None, state=None, capture=False, **request):
        keys = dict(KEYSET, **request.pop('keys', {}))
        out = self.run_gsc(op='highrise_init', world=world if world is not None else self.world(),
                           state=state, capture=capture, keys=keys, launch_dvars=LAUNCH, **request)
        return out['result']

    def placed(self, summary):
        """perk -> elevator key, read from where every part of the machine stands."""
        out = {}
        for perk, row in summary['machines'].items():
            self.assertEqual(row['anchor'], row['trigger'], (perk, row))
            self.assertEqual(row['anchor'], row['bump'], (perk, row))
            self.assertEqual(row['anchor'], row['angles'], (perk, row))
            out[perk] = row['anchor']
        return out

    def linked(self, summary):
        out = {}
        for perk, row in summary['machines'].items():
            expected = 'specialty_weapupgrade' if perk == 'specialty_weapupgrade' else None
            if row['linked'] is not None and expected:
                self.assertEqual(row['perk_type'], expected)
            out[perk] = row['linked']
        return out

    def assert_untouched(self, out):
        self.assertEqual(out['steps'][0], ['map_start', 0], out)
        self.assertEqual(out['initial'], out['after'])
        self.assertEqual(out['calls'], [])
        self.assertFalse(out['exits'])

    # --- format ----------------------------------------------------------

    def format(self, node):
        return self.run_gsc(op='highrise_format', node=node)

    def test_format_roundtrips_both_powers_and_two_layouts(self):
        for layout in (HIGHRISE_FRESH, HIGHRISE_OTHER):
            for power in ('off', 'on'):
                with self.subTest(layout=layout, power=power):
                    node = self.highrise_world_payload(layout, power)
                    self.assertEqual(list(node), ['model', 'version', 'data'])
                    self.assertEqual(node['model'], 'highrise.world')
                    self.assertEqual(node['version'], 1)
                    self.assertEqual(list(node['data']), ['power', 'machines', 'sliquifier'])
                    out = self.format(node)
                    self.assertEqual(out['error'], '')
                    self.assertEqual(out['result']['parsed'],
                                     {'power': power, 'bought': False, 'machines': layout})
                    # No coordinate, floor or timer: every data leaf is text or bool.
                    leaves = [node['data']['power'], node['data']['sliquifier']['bought'],
                              *node['data']['machines'].values()]
                    self.assertTrue(all(isinstance(x, (str, bool)) for x in leaves))
                    self.assertLess(len(json.dumps(node)), 400)

    def test_format_refuses_every_broken_rule(self):
        good = self.highrise_world_payload()

        def changed(path, value):
            node = json.loads(json.dumps(good))
            target = node
            for key in path[:-1]:
                target = target[key]
            if value is KeyError:
                del target[path[-1]]
            else:
                target[path[-1]] = value
            return node

        swapped_partition = dict(HIGHRISE_FRESH, specialty_finalstand='bldg3',
                                 specialty_additionalprimaryweapon='bldg1b')
        cases = {
            'model': changed(['model'], 'highrise.player'),
            'version': changed(['version'], 2),
            'envelope': changed(['extra'], 1),
            'data key': changed(['data', 'timer'], 1),
            'power value': changed(['data', 'power'], 'unknown'),
            'missing id': changed(['data', 'machines', 'specialty_rof'], KeyError),
            'extra id': changed(['data', 'machines', 'specialty_longersprint'], 'bldg3'),
            'duplicate key': changed(['data', 'machines', 'specialty_rof'], 'bldg3d'),
            'unknown key': changed(['data', 'machines', 'specialty_rof'], 'bldg3a'),
            'numeric key': changed(['data', 'machines', 'specialty_rof'], 3),
            'blue on green': changed(['data', 'machines'], swapped_partition),
            'bought type': changed(['data', 'sliquifier', 'bought'], 'yes'),
            'sliquifier key': changed(['data', 'sliquifier', 'built'], True),
        }
        for name, node in cases.items():
            with self.subTest(name):
                out = self.format(node)
                self.assertIsNone(out['result']['parsed'], out)
                self.assertIn('die-rise: invalid highrise.world', out['error'])

    # --- capture at the boundary -----------------------------------------

    def test_boundary_captures_power_layout_and_sliquifier(self):
        for power_on, power in ((0, 'off'), (1, 'on')):
            for layout in (HIGHRISE_FRESH, HIGHRISE_OTHER):
                with self.subTest(power=power, layout=layout):
                    world = self.world(layout=dict(layout), power_on=power_on)
                    out = self.init(world, capture=True)
                    self.assertEqual(out['status'], 'no-save')
                    self.assertEqual(out['capture_error'], '')
                    self.assertEqual(out['captured']['power'],
                                     self.highrise_world_payload(layout, power))

    def test_boundary_reads_the_stock_bought_bit(self):
        world = self.world()
        world['level']['buildable_stubs'][1]['bought'] = 1
        out = self.init(world, capture=True)
        # A taken Sliquifier without a complete bench in the v6 tables is a
        # contradiction: refused, never written.
        self.assertIsNone(out['captured'])
        self.assertEqual(out['capture_error'], 'die-rise: sliquifier bought without a complete table')

    def test_boundary_refuses_an_unreadable_layout(self):
        missing_stub = self.world()
        del missing_stub['level']['buildable_stubs'][1]
        cases = {
            'machine not linked': (self.world(unlinked='specialty_rof'), 'link of specialty_rof'),
            'perks not ready': (self.world(never_link=True), 'perks not ready'),
            'anchor missing': (self.world(anchor_count=6), 'anchor count'),
        }
        for name, (world, detail) in cases.items():
            with self.subTest(name):
                out = self.init(world, capture=True)
                self.assertIsNone(out['captured'])
                self.assertEqual(out['capture_error'],
                                 'die-rise: machine-layout-unreadable (' + detail + ')')
        out = self.init(missing_stub, capture=True)
        self.assertIsNone(out['captured'])
        self.assertEqual(out['capture_error'], 'die-rise: sliquifier-unreadable')

    # --- exhausted solo Quick Revive (design Q2, linkage cross-check) -------

    def test_boundary_accepts_the_stock_exhausted_quick_revive(self):
        # After the third solo grant the stock unlinks, lifts and hides the QR
        # machine and drops its trigger (_zm_perks.gsc:1158-1172, 3317-3384;
        # zm_highrise_elevators.gsc:28-47). The layout stays provable through
        # the anchor and the _linked_ent body left by the linkage.
        for layout in (HIGHRISE_FRESH, HIGHRISE_OTHER):
            with self.subTest(layout=layout):
                out = self.init(self.world(layout=dict(layout), qr_exhausted=True), capture=True)
                qr = out['after']['machines']['specialty_quickrevive']
                self.assertEqual((qr['linked'], qr['hidden']), (None, 1), qr)
                self.assertEqual(qr['linked_ent'], layout['specialty_quickrevive'])
                self.assertIsNone(qr['trigger'])
                self.assertEqual(out['capture_error'], '')
                self.assertEqual(out['captured']['power'], self.highrise_world_payload(layout, 'off'))
                # No machine-state field: the exhausted state lives in the
                # player counters already declared by the schema.
                self.assertEqual(out['captured']['solo_lives_given'], 3)
                self.assertNotIn('specialty_quickrevive', json.dumps(out['captured']['power']['data']['sliquifier']))

    def test_boundary_refuses_an_unexplained_unlinked_machine(self):
        detail = 'die-rise: machine-layout-unreadable (link of {})'
        cases = {
            'QR unlinked without counters': (self.world(unlinked='specialty_quickrevive'),
                                             'specialty_quickrevive'),
            'QR unlinked, flag not raised': (self.world(qr_exhausted={'flag': False}),
                                             'specialty_quickrevive'),
            'QR unlinked, two lives given': (self.world(qr_exhausted={'given': 2}),
                                             'specialty_quickrevive'),
            'QR unlinked, no linkage body': (self.world(qr_exhausted={'keep_linked_ent': False}),
                                             'specialty_quickrevive'),
            'other perk unlinked after QR exhaustion': (
                self.world(qr_exhausted=True, unlinked='specialty_rof'), 'specialty_rof'),
        }
        for name, (world, perk) in cases.items():
            with self.subTest(name):
                out = self.init(world, capture=True)
                self.assertIsNone(out['captured'])
                self.assertEqual(out['capture_error'], detail.format(perk))

    def test_exhausted_quick_revive_roundtrips_through_a_resume(self):
        # Capture on an exhausted match, write it, resume it on a fresh map,
        # then the next boundary must capture again once the stock has
        # re-exhausted QR from the restored counters.
        captured = self.init(self.world(layout=dict(HIGHRISE_OTHER), qr_exhausted=True),
                             capture=True)['captured']
        self.assertIsNotNone(captured)
        saved = self.saved(HIGHRISE_OTHER, solo_lives=0, solo_lives_given=3,
                           perks=['specialty_fastmantle', 'specialty_armorvest'])
        self.assertEqual(saved['power'], captured['power'])
        out = self.resume(saved)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['highrise_layout'], 'applied')
        self.assertIn('machines', out['report']['restored'])
        self.assertNotIn('die-rise-machine-layout', out['report']['unsupported'])
        qr = out['highrise']['machines']['specialty_quickrevive']
        self.assertEqual((qr['linked'], qr['hidden'], qr['linked_ent']),
                         (None, 1, HIGHRISE_OTHER['specialty_quickrevive']), qr)
        self.assertEqual(out['steps'][1][1], 1, out)
        readback = out['steps'][2][1]
        self.assertEqual(readback['power'], self.highrise_world_payload(HIGHRISE_OTHER, 'off'))
        self.assertEqual(readback['solo_lives_given'], 3)

    # --- init-time layout replay (option (b), design Q2bis) ---------------

    def test_saved_layout_is_applied_before_linkage(self):
        out = self.init(state=self.saved(HIGHRISE_OTHER))
        self.assertEqual(out['status'], 'applied', out)
        self.assertTrue(out['error_preserved'])
        self.assertEqual(out['apply_calls'], 1)
        # Before the stock linkage every part already stands on its saved
        # anchor and nothing is linked yet.
        self.assertEqual(self.placed(out['before']), HIGHRISE_OTHER)
        self.assertEqual(set(self.linked(out['before']).values()), {None})
        # The stock linkage then resolves every machine to the saved elevator.
        self.assertEqual(self.placed(out['after']), HIGHRISE_OTHER)
        self.assertEqual(self.linked(out['after']), HIGHRISE_OTHER)
        for perk, key in HIGHRISE_OTHER.items():
            self.assertEqual(out['after']['structs'][key]['script_noteworthy'], perk)
        # The three identity fields travel together.
        self.assertEqual(out['after']['structs'][HIGHRISE_OTHER['specialty_weapupgrade']],
                         {'script_noteworthy': 'specialty_weapupgrade',
                          'model': 'p6_anim_zm_buildable_pap', 'turn_on_notify': 'Pack_A_Punch_on'})
        self.assertEqual(out['calls'], [])

    def test_no_save_keeps_the_stock_draw(self):
        for name, request in {
            'no save': {},
            'pending only': {'pending_state': self.saved(HIGHRISE_OTHER)},
        }.items():
            with self.subTest(name):
                out = self.init(**request)
                self.assertEqual(out['status'], 'no-save', out)
                self.assertEqual(self.placed(out['before']), HIGHRISE_FRESH)
                self.assertEqual(self.linked(out['after']), HIGHRISE_FRESH)

    def test_player_only_save_keeps_the_stock_draw(self):
        out = self.init(state=self.highrise_saved())
        self.assertEqual(out['status'], 'no-world-payload')
        self.assertEqual(self.linked(out['after']), HIGHRISE_FRESH)

    def test_new_game_inherits_the_saved_layout(self):
        # Accepted cost (mod/README.md): while the save exists, a NEW GAME on
        # this identity gets the saved layout; the intent is not known yet.
        for intent in ('new_replace', 'new_nosave', ''):
            with self.subTest(intent=intent):
                out = self.init(state=self.saved(HIGHRISE_OTHER), keys={'sq_intent': intent})
                self.assertEqual(out['status'], 'applied')
                self.assertEqual(self.linked(out['after']), HIGHRISE_OTHER)

    def test_layout_replay_refusals_leave_the_draw_untouched(self):
        qr_moved = dict(HIGHRISE_FRESH, specialty_quickrevive='bldg1b',
                        specialty_finalstand='bldg1c')
        cases = {
            'window closed': (self.world(linked=True), self.saved(HIGHRISE_OTHER),
                              'window-closed: perks ready'),
            'forced QR moved': (self.world(), self.saved(qr_moved),
                                'refused: die-rise: machine-layout: fixed occupant moved specialty_quickrevive'),
            'pap flag': (self.world(pap_flag=True), self.saved(HIGHRISE_OTHER),
                         'refused: die-rise: machine-layout pap flag'),
            'anchor missing': (self.world(anchor_count=6), self.saved(HIGHRISE_OTHER),
                               'refused: die-rise: machine-layout-unreadable (anchor count)'),
        }
        for name, (world, saved, status) in cases.items():
            with self.subTest(name):
                out = self.init(world, state=saved)
                self.assertEqual(out['status'], status)
                self.assertTrue(out['error_preserved'])
                self.assertEqual(out['before']['structs'], self.init(world)['before']['structs'])
                for perk, row in out['before']['machines'].items():
                    self.assertEqual(row['anchor'], HIGHRISE_FRESH[perk])

    def test_same_layout_needs_no_move(self):
        out = self.init(state=self.saved(HIGHRISE_FRESH))
        self.assertEqual(out['status'], 'already')
        self.assertEqual(self.linked(out['after']), HIGHRISE_FRESH)

    # --- resume: power -----------------------------------------------------

    def test_power_off_saved_off_fresh_sends_nothing(self):
        out = self.resume(self.saved(power='off'))
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertNotIn(SWITCH, out['calls'])
        self.assertIn('power', out['report']['restored'])
        self.assertEqual(out['live_power_on'], 0)

    def test_power_on_wakes_the_stock_switch_once(self):
        out = self.resume(self.saved(power='on'))
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual([c for c in out['calls'] if c[0] == 'stock_switch_notify'], [SWITCH])
        # No flag write, no generic power primitive, no clientfield from the mod.
        self.assertNotIn(['generic_power_on'], out['calls'])
        self.assertFalse([c for c in out['calls'] if c[0] in ('flag_set', 'setclientfield')])
        self.assertEqual(out['live_power_on'], 1)
        self.assertEqual(out['highrise']['powered'], 7)
        self.assertIn('power', out['report']['restored'])
        self.assertNotIn('die-rise-power', out['report']['unsupported'])
        self.assertNotIn('die-rise-machines', out['report']['unsupported'])
        # Player first, then the switch (design Q6.3).
        calls = out['calls']
        self.assertLess(max(i for i, c in enumerate(calls) if c[0] in ('setorigin', 'give_perk')),
                        calls.index(SWITCH))
        self.assertFalse(out['exits'])

    def test_power_already_on_is_not_woken_twice(self):
        out = self.resume(self.saved(power='on'), self.world(power_on=1))
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertNotIn(SWITCH, out['calls'])
        self.assertIn('power', out['report']['restored'])

    def test_power_on_unexpected_refuses_before_mutation(self):
        out = self.resume(self.saved(power='off'), self.world(power_on=1))
        self.assert_untouched(out)
        self.assertIn('die-rise: power-on-unexpected', out['error'])

    def test_missing_switch_refuses_before_mutation(self):
        for entity, reason in (('use_elec_switch', 'power-switch-missing'),
                               ('elec_switch', 'power-lever-missing')):
            with self.subTest(entity):
                out = self.resume(self.saved(power='on'), self.world(missing_entity=entity))
                self.assert_untouched(out)
                self.assertIn('die-rise: ' + reason, out['error'])

    def test_power_readback_timeout_is_terminal(self):
        for name, world, detail in (
                ('flag', self.world(fail_power=True), 'flag'),
                ('no listener', self.world(listener=False), 'flag'),
                ('machines', self.world(fail_machines_power=True), 'machines')):
            with self.subTest(name):
                out = self.resume(self.saved(power='on'), world)
                self.assertTrue(out['suspended'], out)
                self.assertEqual(out['exits'], ['exitlevel'])
                self.assertIn('die-rise: power-readback (' + detail + ')', out['failure_error'])
                self.assertIn('irreversible phase entered; rollback forbidden', out['failure_error'])
                self.assertEqual([c for c in out['calls'] if c[0] == 'stock_switch_notify'], [SWITCH])

    def test_player_rollback_happens_before_the_switch(self):
        # The save contradicts the map's stock perk: the player readback fails
        # and rolls back. Power is irreversible and must not have been sent.
        out = self.resume(self.saved(power='on', perks=['specialty_armorvest']))
        self.assertEqual(out['steps'][0], ['map_start', 0], out)
        self.assertIn('rollback succeeded', out['error'])
        self.assertNotIn(SWITCH, out['calls'])
        self.assertEqual(out['live_power_on'], 0)
        self.assertFalse(out['exits'])

    # --- resume: machine layout -------------------------------------------

    def test_resume_restores_the_saved_layout(self):
        out = self.resume(self.saved(HIGHRISE_OTHER, power='on'))
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['highrise_layout'], 'applied')
        self.assertEqual(self.linked(out['highrise']), HIGHRISE_OTHER)
        self.assertIn('machines', out['report']['restored'])
        self.assertNotIn('die-rise-machine-layout', out['report']['unsupported'])
        # The boundary after the resume writes the same layout again.
        self.assertEqual(out['steps'][2][1]['power'],
                         self.highrise_world_payload(HIGHRISE_OTHER, 'on'))

    def test_closed_window_keeps_the_fresh_layout_with_a_warning(self):
        out = self.resume(self.saved(HIGHRISE_OTHER, power='on'), self.world(linked=True))
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['highrise_layout'], 'window-closed: perks ready')
        self.assertEqual(self.linked(out['highrise']), HIGHRISE_FRESH)
        self.assertIn('die-rise-machine-layout', out['report']['unsupported'])
        self.assertNotIn('machines', out['report']['restored'])
        self.assertIn("die-rise-machine-layout: saved perk machine layout could not be replayed;"
                      " machines keep this match's elevator draw", out['warning'])
        # Power still restored.
        self.assertIn('power', out['report']['restored'])
        self.assertEqual(out['live_power_on'], 1)

    def test_forced_revive_moved_refuses_before_mutation(self):
        qr_moved = dict(HIGHRISE_FRESH, specialty_quickrevive='bldg1b',
                        specialty_finalstand='bldg1c')
        out = self.resume(self.saved(qr_moved))
        self.assert_untouched(out)
        self.assertIn('die-rise: forced-revive-moved', out['error'])

    def test_unreadable_layout_at_the_gate_refuses_before_mutation(self):
        for name, world, reason in (
                ('unlinked', self.world(unlinked='specialty_rof'),
                 'die-rise: machine-layout-unreadable (link of specialty_rof)'),
                ('perks never ready', self.world(never_link=True), 'die-rise: perks-not-ready')):
            with self.subTest(name):
                out = self.resume(self.saved(power='on'), world)
                self.assert_untouched(out)
                self.assertIn(reason, out['error'])

    def test_generic_power_is_never_planned_on_die_rise(self):
        for power in ('on', 'off'):
            with self.subTest(power=power):
                out = self.resume(self.saved(power=power))
                self.assertEqual(out['steps'][0], ['map_start', 1], out)
                self.assertNotIn(['generic_power_on'], out['calls'])
                self.assertFalse([k for k in out['report']['unsupported']
                                  if k.startswith('power-')], out['report'])

    def test_benches_stay_refused_with_a_world_payload(self):
        saved = self.saved(power='on')
        saved['buildables'] = {'tables': [
            {'id': 'springpad_zm@0_0_0', 'state': 'partial',
             'counts': {'p6_zm_buildable_tramplesteam_door': 1}}], 'carried': []}
        out = self.resume(saved)
        self.assert_untouched(out)
        self.assertIn('die-rise: map progression is not restorable in this version', out['error'])

    def test_bought_without_a_complete_bench_refuses(self):
        out = self.resume(self.saved(power='on', bought=True))
        self.assert_untouched(out)
        self.assertIn('die-rise: sliquifier bought without a complete table', out['error'])

    def test_legacy_player_save_still_resumes_player_only(self):
        out = self.resume(self.highrise_saved())
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['highrise_layout'], 'no-world-payload')
        self.assertIn('die-rise-machines', out['report']['unsupported'])
        self.assertIn('die-rise-power', out['report']['unsupported'])
        self.assertNotIn(SWITCH, out['calls'])
        # Never promoted: the boundary writes a fresh world payload instead.
        self.assertEqual(out['steps'][2][1]['power'], self.highrise_world_payload())

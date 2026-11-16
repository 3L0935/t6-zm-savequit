"""Mob of the Dead (zm_prison): the `quest` part of prison.world v2.

Design (read in place, not restated): research/prison-quest.md §5 (format,
capture, replay, names) and §7 (tests). These tests run the real core capture,
the prison adapter and its quest files (mod/_savequit_prison_quest.gsc,
_savequit_prison_transport.gsc, _savequit_prison_brutus.gsc), the format
(_savequit_prison_format.gsc) and the envelope (_savequit_prison_world.gsc)
through the offline runner, on the quest fixture of tools/lib/gsc_offline.js
(prisonQuestWorld): three generator panels and their stock threads, three soul
catchers and their poll threads, the gondola and its two shockboxes, the
Brutus tracker's ints. They are not device acceptance: the experiments of
research/prison-quest.md §8 remain to be run.

Guarantees:
- every field of the part round-trips: through its one builder and strict
  parser (QuestFormatTests), and from a live capture through the restore
  (QuestRoundTripTests);
- every new rule refuses under its own name: each capture refusal on the live
  world, each parser rule, each restore refusal before any mutation, each
  readback as a terminal failure (QuestFormatTests, QuestCaptureRefusalTests,
  QuestRestoreRefusalTests);
- a v1 world stays readable and names the absent part (QuestCompatibilityTests);
- removing a guard turns its test red (QuestMutationTests).
"""
from pathlib import Path

from prison_afterlife_tests import (FRESH_QUEST, PrisonCase, ROUND, named, power, saved_state, writes)

QU = 'refuse:prison-quest-unobservable'
QM = 'refuse:prison-quest-in-motion'
QB = 'refuse:prison-brutus-alive'
QS = 'refuse:prison-quest-bad-shape'
QF = 'refuse:prison-quest-live-not-fresh'
QR = 'restore: prison quest readback'
QUEST_SENTENCES = {
    QU: 'QUEST STATE UNREADABLE', QM: 'QUEST STEP IN PROGRESS', QB: 'BRUTUS STILL ALIVE',
    QS: 'RESUME REFUSED: QUEST DATA INVALID', QF: 'RESUME REFUSED: MAP QUEST ALREADY STARTED',
    QR: 'RESUME FAILED: QUEST STATE NOT RESTORED',
}
ROOT = Path(__file__).resolve().parents[2]


def quest(**changes):
    out = dict(FRESH_QUEST)
    out.update(changes)
    return out


def saved(q, **changes):
    """A v2 Mob save at round 10 carrying the quest part `q`."""
    return saved_state(power=power(1, ['sleight_on'], quest=q), **changes)


class QuestCase(PrisonCase):
    def fmt(self, **request):
        return self.run_gsc(op='prison_quest_format', **request)['result']

    def quest_capture(self, q, **cfg):
        cfg = dict(cfg)
        cfg['quest'] = q
        return self.capture(cfg)

    def check_quest_untouched(self, out, label):
        self.assertEqual(out['steps'][:1], [['map_start', 0]], out['failure_error'])
        self.assertIn(label + ': ' + QUEST_SENTENCES[label], out['failure_error'])
        self.assertEqual(writes(out), [])
        self.assertFalse(out['exits'])

    def check_quest_terminal(self, out, detail):
        self.assertTrue(out['suspended'], out['failure_error'])
        self.assertEqual(out['exits'], ['exitlevel'])
        self.assertIn(QR + ': ' + QUEST_SENTENCES[QR] + ' (' + detail + ')', out['failure_error'])

    def quest_of(self, state):
        node = state['power']
        self.assertEqual((node['model'], node['version']), ('prison.world', 2))
        return node['data']['quest']


# --- format ------------------------------------------------------------------

class QuestFormatTests(QuestCase):
    BUILDS = {
        'fresh': ({'generator': 0, 'wolves': [0, 0, 0], 'gondola': 0, 'brutus': [0, 0, 5]},
                  {'generator': 0, 'wolves': '000', 'gondola': 0, 'brutus': [0, 0, 5]}),
        'generator 1': ({'generator': 1, 'wolves': [0, 0, 0], 'gondola': 0, 'brutus': [0, 0, 5]}, None),
        'generator 3': ({'generator': 3, 'wolves': [0, 0, 0], 'gondola': 0, 'brutus': [0, 0, 5]}, None),
        'wolves partial': ({'generator': 0, 'wolves': [6, 3, 0], 'gondola': 0, 'brutus': [0, 0, 5]},
                           {'generator': 0, 'wolves': '630', 'gondola': 0, 'brutus': [0, 0, 5]}),
        'wolves charged': ({'generator': 0, 'wolves': [6, 6, 6], 'gondola': 0, 'brutus': [0, 0, 5]}, None),
        'gondola roof': ({'generator': 0, 'wolves': [0, 0, 0], 'gondola': 1, 'brutus': [0, 0, 5]}, None),
        'gondola docks': ({'generator': 0, 'wolves': [0, 0, 0], 'gondola': 2, 'brutus': [0, 0, 5]}, None),
        'brutus played': ({'generator': 2, 'wolves': [1, 0, 6], 'gondola': 2, 'brutus': [4, 19, 23]}, None),
    }

    def test_each_field_roundtrips_through_its_one_declaration(self):
        for case, (build, expected) in self.BUILDS.items():
            with self.subTest(case=case):
                built = self.fmt(build=build)['built']
                if expected is not None:
                    self.assertEqual(built, expected)
                self.assertEqual(list(built), ['generator', 'wolves', 'gondola', 'brutus'])
                out = self.fmt(node=built, round=20)
                self.assertEqual(out['error'], '')
                self.assertEqual(out['parsed'], build)

    REJECTS = {
        'not an object': ([], 'not an object'),
        'missing key': ({'generator': 0, 'wolves': '000', 'gondola': 0}, 'keys'),
        'extra key': (dict(FRESH_QUEST, spoon=1), 'keys'),
        'renamed key': ({'generator': 0, 'wolves': '000', 'gondola': 0, 'brute': [0, 0, 5]}, 'keys'),
        'generator 4': (quest(generator=4), 'generator'),
        'generator string': (quest(generator='3'), 'generator'),
        'generator negative': (quest(generator=-1), 'generator'),
        'wolves short': (quest(wolves='00'), 'wolves'),
        'wolves long': (quest(wolves='0000'), 'wolves'),
        'wolves seven': (quest(wolves='070'), 'wolves'),
        'wolves letter': (quest(wolves='0a0'), 'wolves'),
        'wolves number': (quest(wolves=0), 'wolves'),
        'gondola 3': (quest(gondola=3), 'gondola'),
        'gondola string': (quest(gondola='roof'), 'gondola'),
        'brutus short': (quest(brutus=[0, 5]), 'brutus'),
        'brutus object': (quest(brutus={'count': 0}), 'brutus'),
        'brutus negative': (quest(brutus=[0, 0, -1]), 'brutus'),
        'brutus count without round': (quest(brutus=[1, 0, 5]), 'brutus count'),
        'brutus round without count': (quest(brutus=[0, 7, 5]), 'brutus count'),
        'brutus last after the save': (quest(brutus=[1, 21, 25]), 'brutus last round'),
        'brutus next zero': (quest(brutus=[0, 0, 0]), 'brutus next round'),
    }

    def test_each_rule_rejects_by_name(self):
        for case, (node, rule) in self.REJECTS.items():
            with self.subTest(case=case):
                out = self.fmt(node=node, round=20)
                self.assertIsNone(out['parsed'])
                self.assertEqual(out['error'], QS + ': ' + QUEST_SENTENCES[QS] + ' (' + rule + ')')

    def test_every_label_has_its_sentence(self):
        # One declaration: each name and its HUD sentence live in the format.
        text = (ROOT / 'mod/_savequit_prison_format.gsc').read_text()
        for label, sentence in QUEST_SENTENCES.items():
            with self.subTest(label=label):
                self.assertIn('"%s"' % label, text)
                self.assertIn('"%s"' % sentence, text)



# --- capture -> restore, one field at a time -----------------------------------

class QuestRoundTripTests(QuestCase):
    def test_fresh_world_captures_the_fresh_part_and_replays_nothing(self):
        state = self.check_captured(self.quest_capture({}))
        self.assertEqual(self.quest_of(state), FRESH_QUEST)
        out = self.transaction(state)
        self.check_resumed(out)
        self.assertIn('quest', out['report']['restored'])
        self.assertEqual(named(out, 'generator_damage', 'wolf_notify'), [])
        self.assertEqual(out['prison']['quest']['generator'], 0)

    def test_generator_partial_roundtrips_through_the_stock_panel_path(self):
        state = self.check_captured(self.quest_capture({'generator': {'n': 2}}))
        self.assertEqual(self.quest_of(state)['generator'], 2)
        out = self.transaction(state)
        self.check_resumed(out)
        self.assertEqual(named(out, 'generator_damage'), [['generator_damage', 1, 'level'],
                                                           ['generator_damage', 2, 'level']])
        self.assertEqual(out['prison']['quest']['generator'], 2)
        self.assertEqual(out['prison']['quest']['generator_done'], 0)
        self.assertIn('prison-quest:generator-panel-order', out['report']['unsupported'])

    def test_generator_complete_sets_the_stock_flag(self):
        state = self.check_captured(self.quest_capture({'generator': {'n': 3}}))
        self.assertEqual(self.quest_of(state)['generator'], 3)
        out = self.transaction(state)
        self.check_resumed(out)
        self.assertEqual(out['prison']['quest']['generator'], 3)
        self.assertEqual(out['prison']['quest']['generator_done'], 1)
        self.assertNotIn('prison-quest:generator-panel-order', out['report']['unsupported'])

    def test_wolves_partial_roundtrip_feeds_each_wolf_once(self):
        state = self.check_captured(self.quest_capture({'wolves': {'souls': [6, 3, 0]}}))
        self.assertEqual(self.quest_of(state)['wolves'], '630')
        out = self.transaction(state)
        self.check_resumed(out)
        q = out['prison']['quest']
        self.assertEqual(q['wolves'], [6, 3, 0])
        self.assertEqual(q['wolves_charged'], [1, 0, 0])
        self.assertEqual((q['wolves_counter'], q['wolves_flag']), (1, 0))
        self.assertEqual(named(out, 'wolf_notify'), [['wolf_notify', 0, 'first_zombie_killed_in_zone'],
                                                     ['wolf_notify', 1, 'first_zombie_killed_in_zone']])
        self.assertNotIn('prison-quest:tomahawk-pickup-again', out['report']['unsupported'])

    def test_wolves_charged_set_the_level_flag_and_name_the_tomahawk(self):
        state = self.check_captured(self.quest_capture({'wolves': {'souls': [6, 6, 6]}}))
        self.assertEqual(self.quest_of(state)['wolves'], '666')
        out = self.transaction(state)
        self.check_resumed(out)
        q = out['prison']['quest']
        self.assertEqual((q['wolves_counter'], q['wolves_flag']), (3, 1))
        self.assertIn('prison-quest:tomahawk-pickup-again', out['report']['unsupported'])

    def test_gondola_at_roof_replayed_through_the_roof_box(self):
        lit = ['gondola_powered_on_docks', 'gondola_powered_on_roof']
        state = self.check_captured(self.capture({'others_lit': lit, 'quest': {'gondola': {'powered': 1}}}))
        self.assertEqual(self.quest_of(state)['gondola'], 1)
        out = self.transaction(state)
        self.check_resumed(out)
        self.assertEqual((out['prison']['quest']['gondola'], out['prison']['quest']['gondola_location']), (1, 'roof'))
        hits = [c[1] for c in named(out, 'shockbox_damage') if c[1].startswith('gondola')]
        self.assertEqual(hits, ['gondola_powered_on_roof', 'gondola_powered_on_docks'])
        for box in lit:
            self.assertNotIn('prison:shockbox-unreplayed:' + box, out['report']['unsupported'])
        self.assertNotIn('prison:gondola-docks-resumed-at-roof', out['report']['unsupported'])

    def test_gondola_at_docks_resumes_at_roof_named(self):
        lit = ['gondola_powered_on_docks', 'gondola_powered_on_roof']
        state = self.check_captured(self.capture({'others_lit': lit,
                                                  'quest': {'gondola': {'powered': 1, 'location': 'docks'}}}))
        self.assertEqual(self.quest_of(state)['gondola'], 2)
        out = self.transaction(state)
        self.check_resumed(out)
        self.assertEqual(out['prison']['quest']['gondola_location'], 'roof')
        self.assertIn('prison:gondola-docks-resumed-at-roof', out['report']['unsupported'])
        # Never the docks box: that one would start a 10 s ride.
        self.assertEqual([c[1] for c in named(out, 'shockbox_damage') if c[1].startswith('gondola')][0],
                         'gondola_powered_on_roof')

    def test_brutus_schedule_roundtrips_by_readback(self):
        state = self.check_captured(self.quest_capture({'brutus': {'round_count': 3, 'last': 11, 'next': 16}}))
        self.assertEqual(self.quest_of(state)['brutus'], [3, 11, 16])
        out = self.transaction(state)
        self.check_resumed(out)
        self.assertEqual(out['prison']['quest']['brutus'], [3, 11, 16])
        self.assertNotIn('prison:brutus-round-deferred', out['report']['unsupported'])

    def test_brutus_round_drawn_for_the_saved_round_is_named(self):
        state = self.check_captured(self.quest_capture({'brutus': {'round_count': 2, 'last': 8, 'next': ROUND}}))
        out = self.transaction(state)
        self.check_resumed(out)
        self.assertEqual(out['prison']['quest']['brutus'], [2, 8, ROUND])
        self.assertIn('prison:brutus-round-deferred', out['report']['unsupported'])

    def test_quest_replays_after_the_craftables(self):
        state = self.check_captured(self.quest_capture({'generator': {'n': 1}}))
        out = self.transaction(state)
        self.check_resumed(out)
        kinds = [c[0] for c in out['calls']]
        self.assertIn('generator_damage', kinds)
        box = kinds.index('shockbox_damage') if 'shockbox_damage' in kinds else -1
        self.assertLess(box, kinds.index('generator_damage'))


# --- capture refusals (one per rule) --------------------------------------------

class QuestCaptureRefusalTests(QuestCase):
    UNOBSERVABLE = {
        'panel missing': {'generator': {'missing': 2}},
        'wolf set short': {'wolves': {'size': 2}},
        'wolf field unset': {'wolves': {'unset': ['is_eating']}},
        'brutus tracker off': {'brutus': {'enabled': 0}},
        'brutus field unset': {'brutus': {'unset': ['next_brutus_round']}},
        'gondola location': {'gondola': {'location': 'nowhere'}},
    }

    def test_unobservable_part_refused(self):
        for case, q in self.UNOBSERVABLE.items():
            with self.subTest(case=case):
                self.check_refused(self.quest_capture(q), QU)

    IN_MOTION = {
        'generator poll pending': {'generator': {'n': 3, 'done': 0}},
        'wolf eating': {'wolves': {'eating': 1, 'souls': [0, 2, 0]}},
        'wolf check pending': {'wolves': {'souls': [6, 0, 0], 'charged': [0, 0, 0], 'counter': 0, 'stuck': 1}},
        'wolf counter behind': {'wolves': {'souls': [6, 0, 0], 'counter': 0}},
        'wolf flag pending': {'wolves': {'souls': [6, 6, 6], 'flag': 0}},
        'gondola riding': {'gondola': {'powered': 1, 'in_motion': 1}},
        'gondola moving field': {'gondola': {'powered': 1, 'moving': 1}},
    }

    def test_step_in_motion_refused(self):
        for case, q in self.IN_MOTION.items():
            with self.subTest(case=case):
                self.check_refused(self.quest_capture(q), QM)

    def test_gondola_powering_up_refused(self):
        # A box lit, the doors still moving: gondola_initialized not yet set.
        out = self.capture({'others_lit': ['gondola_powered_on_roof'], 'quest': {'gondola': {'powered': 0}}})
        self.check_refused(out, QM)

    def test_brutus_alive_refused(self):
        self.check_refused(self.quest_capture({'brutus': {'alive': 1, 'round_count': 1, 'last': 12}}), QB)

    def test_quest_rules_run_after_the_machines(self):
        # C7 (trip in progress) is decided before any quest rule.
        out = self.capture({'characters_in_nml': 1, 'quest': {'brutus': {'alive': 1}}})
        self.check_refused(out, 'refuse:prison-trip-in-progress')

    def test_round_seam_notice_carries_the_quest_sentence(self):
        # The sentence comes from _savequit_prison_format::sentence, which the
        # seam already uses for every Mob name (_savequit_integration.gsc:370).
        text = (ROOT / 'mod/_savequit_integration.gsc').read_text()
        self.assertIn('scripts\\zm\\_savequit_prison_format::sentence(reason)', text)


# --- restore refusals and terminal readbacks -------------------------------------

class QuestRestoreRefusalTests(QuestCase):
    def test_bad_shape_refused_before_mutation(self):
        out = self.transaction(saved(quest(generator=4)))
        self.check_quest_untouched(out, QS)
        self.assertIn('(generator)', out['failure_error'])

    NOT_FRESH = {
        'generator': {'generator': {'n': 1}},
        'wolf fed': {'wolves': {'souls': [0, 1, 0]}},
        'gondola powered': {'gondola': {'powered': 1}},
        'gondola away': {'gondola': {'location': 'docks'}},
        'brutus counted': {'brutus': {'round_count': 1, 'last': 9}},
        'brutus tracker off': {'brutus': {'enabled': 0}},
    }

    def test_live_world_not_fresh_refused_before_mutation(self):
        for case, live in self.NOT_FRESH.items():
            with self.subTest(case=case):
                out = self.transaction(saved(quest(generator=1)), {'quest': live})
                self.check_quest_untouched(out, QF)

    def test_generator_readback_is_terminal(self):
        out = self.transaction(saved(quest(generator=2)), {'quest': {'generator': {'stuck': 1}}})
        self.check_quest_terminal(out, 'generator count')

    def test_gondola_readback_is_terminal(self):
        out = self.transaction(saved(quest(gondola=1)), {'quest': {'gondola': {'stuck': 1}}})
        self.check_quest_terminal(out, 'gondola not powered')

    def test_wolves_readback_is_terminal(self):
        out = self.transaction(saved(quest(wolves='600')), {'quest': {'wolves': {'stuck': 1}}})
        self.check_quest_terminal(out, 'wolves charged')

    def test_brutus_readback_is_terminal(self):
        out = self.transaction(saved(quest(brutus=[2, 8, 14])), {'quest': {'brutus': {'stuck': 1}}})
        self.check_quest_terminal(out, 'brutus')


# --- compatibility ------------------------------------------------------------------

class QuestCompatibilityTests(QuestCase):
    def test_v1_world_resumes_and_names_the_absent_part(self):
        out = self.transaction(saved_state())
        self.check_resumed(out)
        self.assertIn('prison-quest:save-predates-quest', out['report']['unsupported'])
        self.assertNotIn('quest', out['report']['restored'])
        self.assertEqual(named(out, 'generator_damage', 'wolf_notify'), [])

    def test_v1_world_keeps_naming_the_gondola_boxes(self):
        lit = ['gondola_powered_on_roof']
        out = self.transaction(saved_state(power=power(1, ['sleight_on'], lit)))
        self.check_resumed(out)
        self.assertIn('prison:shockbox-unreplayed:gondola_powered_on_roof', out['report']['unsupported'])

    def test_v2_capture_writes_every_field_at_once(self):
        q = {'generator': {'n': 1}, 'wolves': {'souls': [2, 0, 6]}, 'brutus': {'round_count': 1, 'last': 9, 'next': 14}}
        state = self.check_captured(self.quest_capture(q))
        self.assertEqual(self.quest_of(state), {'generator': 1, 'wolves': '206', 'gondola': 0, 'brutus': [1, 9, 14]})
        out = self.transaction(state)
        self.check_resumed(out)
        r = out['prison']['quest']
        self.assertEqual((r['generator'], r['wolves'], r['brutus']), (1, [2, 0, 6], [1, 9, 14]))


# --- mutations: each guard bites -------------------------------------------------------

class QuestMutationTests(QuestCase):
    """Each mutant removes one guard; its test must then see the unguarded
    outcome (a save written, a mutation reached, a soft resume), not merely
    the absence of the name. A runner crash is never accepted as a bite."""

    def bite(self, file, old, new, request):
        out = self.mutated(file, old, new, request)
        self.assertNotIn('crashed', out, out.get('crashed'))
        return out

    def test_in_motion_guard_removed_bites(self):
        old = '    if (w.eating || w.stale || t.moving) return scripts\\zm\\_savequit_prison_format::quest_in_motion_label();\n'
        out = self.bite('_savequit_prison_quest.gsc', old, '',
                        lambda: self.quest_capture({'wolves': {'eating': 1, 'souls': [0, 2, 0]}}))
        self.assertIsNotNone(out['state'], 'a wolf mid-feed must not be saved')

    def test_brutus_alive_guard_removed_bites(self):
        old = '    if (b.alive) return scripts\\zm\\_savequit_prison_format::brutus_alive_label();\n'
        out = self.bite('_savequit_prison_quest.gsc', old, '',
                        lambda: self.quest_capture({'brutus': {'alive': 1, 'round_count': 1, 'last': 12}}))
        self.assertIsNotNone(out['state'], 'a live Brutus must not be saved')

    def test_live_fresh_guard_removed_bites(self):
        old = '    if (g.n != 0 || g.done) return "generator";\n'
        out = self.bite('_savequit_prison_quest.gsc', old, '',
                        lambda: self.transaction(saved(quest(generator=1)), {'quest': {'generator': {'n': 1}}}))
        self.assertNotIn(QF, out['failure_error'] or '')
        self.assertTrue(named(out, 'generator_damage'), 'the replay ran on a played world')

    def test_generator_readback_removed_bites(self):
        old = '    if (g.n != n) return fail("generator count");\n'
        out = self.bite('_savequit_prison_quest.gsc', old, '',
                        lambda: self.transaction(saved(quest(generator=2)), {'quest': {'generator': {'stuck': 1}}}))
        self.assertEqual(out['steps'][0], ['map_start', 1], 'a dropped panel resumed as if replayed')
        self.assertEqual(out['prison']['quest']['generator'], 0)

    def test_wolf_first_feed_notify_removed_bites(self):
        old = '        all[i] notify("first_zombie_killed_in_zone");\n'
        out = self.bite('_savequit_prison_quest.gsc', old, '',
                        lambda: self.transaction(saved(quest(wolves='300'))))
        self.assertEqual(out['steps'][0], ['map_start', 1])
        self.assertEqual(named(out, 'wolf_notify'), [], 'the wolf never shows its intro')

    def test_docks_box_instead_of_roof_bites(self):
        old = '    b = box(roof_box_id());\n'
        out = self.bite('_savequit_prison_transport.gsc', old, '    b = box(docks_box_id());\n',
                        lambda: self.transaction(saved(quest(gondola=1))))
        self.check_quest_terminal(out, 'gondola not powered')

"""Offline lint for the engine surface of the Saved Games panel HUD.

The renderer executes offline with HUD mocks; this lint additionally checks: every engine function or method it calls
is registered in the extracted builtin tables of BOTH builds. That turns
"Android rendering unverified" into "the calls exist in the Android guest
image"; it says nothing about what the engine draws.

Three source-shape guards cover the review findings that would otherwise only
be checked by reading the file: the per-event session guard, the layer order,
and the alpha of the spare text lines.

Tables:
    research/evidence/guest-builtins.json  (Android aarch64 guest)
    research/evidence/pc-builtins.json     (Plutonium PC t6zm.exe)
"""
import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[2]
MOD = ROOT / 'mod'

# GSC language operators and keywords, not builtin table entries.
LANGUAGE = {'isdefined', 'int', 'float', 'if', 'else', 'while', 'for',
            'switch', 'case', 'default', 'return', 'wait', 'break', 'continue',
            'endon', 'waittill'}


def definitions():
    """Every function defined by the mod's own scripts."""
    names = set()
    for path in MOD.glob('*.gsc'):
        names.update(re.findall(r'^([A-Za-z_]\w*)\s*\([^)\n]*\)\s*\{',
                                path.read_text(), re.M))
    return names


def engine_calls(source):
    """Identifiers used as a call and not defined by the mod itself."""
    local = definitions()
    # Strip comments: prose mentions module names followed by a parenthesis.
    source = re.sub(r'//[^\n]*', '', source)
    # Drop namespace qualifiers (scripts\zm\_savequit_x::fn) so only the called
    # function name remains; those are mod functions and are not engine calls.
    source = re.sub(r'[A-Za-z_][\w\\]*::', '', source)
    called = set(re.findall(r'([A-Za-z_]\w*)\s*\(', source))
    return {name for name in called if name not in local and name not in LANGUAGE}


def table_names(path):
    data = json.loads(path.read_text())
    rows = data['rows'] if isinstance(data, dict) else data
    return {row['name']: row for row in rows}


def stock_player_calls(source):
    """True when the source calls the stock `get_players()` script helper.

    Comments are stripped first: the entry's own note quotes the incident, and
    the guard is about code. `getplayers(` must not match.
    """
    return bool(re.search(r'\bget_players\s*\(', re.sub(r'//[^\n]*', '', source)))


class HudLintTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = (MOD / '_savequit_hud.gsc').read_text()
        cls.guest = table_names(ROOT / 'research/evidence/guest-builtins.json')
        cls.pc = table_names(ROOT / 'research/evidence/pc-builtins.json')

    def assert_registered(self, calls):
        for name in sorted(calls):
            with self.subTest(call=name):
                self.assertTrue(name in self.guest,
                                f'{name} is not in the Android guest builtin table')
                self.assertTrue(name in self.pc,
                                f'{name} is not in the PC builtin table')
                for label, table in (('guest', self.guest), ('pc', self.pc)):
                    self.assertRegex(table[name]['entry'], r'^0x[0-9a-f]+$',
                                     f'{name} has no entry address in the {label} table')

    def test_every_engine_call_is_registered_on_both_builds(self):
        calls = engine_calls(self.source)
        # A guard against the lint silently matching nothing.
        self.assertIn('newclienthudelem', calls)
        self.assertIn('settext', calls)
        self.assert_registered(calls)

    def test_the_provider_engine_surface_is_exactly_what_is_documented(self):
        # The provider draws through the HUD and reads through the store, so its
        # own engine surface includes formatting, the frame clock and the
        # deferred intent write. Anything else is either
        # a mod function or a call that would not resolve on the phone; the exact
        # set keeps that surface from growing unnoticed.
        calls = engine_calls((MOD / '_savequit_provider.gsc').read_text())
        self.assertEqual(calls, {'getsubstr', 'spawnstruct', 'toupper', 'setdvar', 'gettime'})
        self.assert_registered(calls)

    def test_the_shared_player_lookup_calls_the_guest_builtin(self):
        # `getplayers()` is a builtin on both builds; the stock script helper
        # `get_players()` is not registered on the Android guest, which was the
        # incident (research/android-call-surface.md). One definition, one place.
        calls = engine_calls((MOD / '_savequit_players.gsc').read_text())
        self.assertEqual(calls, {'getplayers'})
        self.assert_registered(calls)

    def test_no_mod_script_calls_the_stock_player_helper(self):
        self.assertTrue(stock_player_calls('players = get_players();'),
                        'the guard must detect the stock helper at all')
        offenders = {path.name for path in MOD.glob('*.gsc')
                     if stock_player_calls(path.read_text())}
        self.assertEqual(offenders, set(),
                         'use getplayers() or _savequit_players::sq_first_player()')

    def test_every_bound_button_has_a_polling_branch(self):
        bound = set(re.findall(r'add\(out, "(\w+)",', (MOD / '_savequit_input.gsc').read_text()))
        pressed = re.search(r'\npressed\(player, button\)\s*\{(.*?)\n\}', self.source, re.S)
        self.assertIsNotNone(pressed, 'pressed() not found in _savequit_hud.gsc')
        handled = set(re.findall(r'button == "(\w+)"', pressed.group(1)))
        self.assertTrue(bound)
        self.assertEqual(bound, handled)

    # --- the one-bit mapping, enforced -------------------------------------
    #
    # research/gsc-input-and-pause.md §1.1/§1.5 measures the whole input
    # surface on both builds: no direction, dpad, axis, mouse or key-state
    # reader exists, so a panel can only be driven by gameplay-button bits.
    # These guards keep the mod inside that surface: a dead read, a stub or a
    # bot-input writer would compile and silently never fire on the phone.

    # Dead / stub / write-only names of the input vocabulary (§1.1).
    DEAD_INPUT = {
        'buttonpressed': 'returns 0 unconditionally (guest 0xa15b3c, PC 0x857ff0)',
        'getnormalizedmovement': 'stub (guest 0x3941cc, PC 0xa30d90)',
        'getnormalizedcameramovement': 'stub (guest 0x3941cc, PC 0xa30d90)',
        'getcontrollertype': 'stub (guest 0x3941cc, PC 0xa30d90)',
        'pressusebutton': 'writes bot input, never reads the local player',
        'pressattackbutton': 'writes bot input, never reads the local player',
        'pressdtpbutton': 'writes bot input, never reads the local player',
        'pressads': 'writes bot input, never reads the local player',
        'pressmelee': 'writes bot input, never reads the local player',
    }

    def real_button_reads(self):
        """The 16 ``*buttonpressed`` reads that test a real button bit.

        Derived from the two builtin inventories rather than hardcoded: the
        count is the §1.1 measurement (16), so a table that gains or loses a
        row fails here instead of changing the mapping silently.
        """
        names = {n for n in self.guest if re.fullmatch(r'[a-z0-9]+buttonpressed', n)}
        names &= set(self.pc)
        return names - {'buttonpressed'}

    def pressed_table(self):
        """(short button -> builtin method) as `pressed()` dispatches it."""
        body = re.search(r'\npressed\(player, button\)\s*\{(.*?)\n\}', self.source, re.S).group(1)
        return dict(re.findall(r'button == "(\w+)"\)\s*return player (\w+)\(\);', body))

    def test_no_dead_stub_or_write_only_input_builtin_is_called(self):
        # The guard must actually bite: keep a positive control so a regex that
        # stopped matching cannot pass as "nothing calls a dead builtin".
        sample = 'held = player buttonpressed();\nmove = player getnormalizedmovement();'
        for name in ('buttonpressed', 'getnormalizedmovement'):
            self.assertRegex(sample, rf'\b{name}\s*\(')
        self.assertNotRegex('held = player usebuttonpressed();', r'\bbuttonpressed\s*\(',
                            'usebuttonpressed must not match the dead builtin')
        for path in MOD.glob('*.gsc'):
            source = re.sub(r'//[^\n]*', '', path.read_text())
            for name, why in self.DEAD_INPUT.items():
                with self.subTest(file=path.name, builtin=name):
                    self.assertNotRegex(source, rf'\b{name}\s*\(',
                                        f'{path.name} calls {name}: {why}')

    def test_every_mapped_button_is_one_of_the_sixteen_real_bit_reads(self):
        reads = self.real_button_reads()
        self.assertEqual(len(reads), 16,
                         'the real button-read set changed; re-measure before '
                         'trusting the mapping (research/gsc-input-and-pause.md §1.1)')
        self.assertNotIn('buttonpressed', reads)
        for button in sorted(set(self.pressed_table())):
            with self.subTest(button=button):
                self.assertIn(self.pressed_table()[button], reads,
                              f'{button} does not dispatch to a real button read')
                self.assertNotIn(self.pressed_table()[button], self.DEAD_INPUT)

    def test_the_binding_table_is_one_bit_per_button_and_reaches_every_event(self):
        source = re.sub(r'//[^\n]*', '', (MOD / '_savequit_input.gsc').read_text())
        rows = re.findall(r'add\(out, "(\w+)", "(\w+)", "([^"]*)"\);', source)
        self.assertTrue(rows, 'bindings() declares no row')
        buttons = [row[0] for row in rows]
        events = [row[1] for row in rows]
        # One bit per physical button: a button bound twice would emit two
        # events from the same press and make the panel act on itself.
        self.assertEqual(len(buttons), len(set(buttons)), 'a button is bound twice')
        # The panel model defines the vocabulary; the table may not invent one.
        action = re.search(r'\naction\(m, event\)\s*\{(.*?)\n\}',
                           (MOD / '_savequit_panel.gsc').read_text(), re.S).group(1)
        self.assertEqual(set(events), set(re.findall(r'event == "(\w+)"', action)),
                         'the binding events and panel::action disagree')
        # Movement, confirm and back must each be reachable, or the surface is
        # unusable however the physical buttons are named.
        self.assertEqual(set(events), {'up', 'down', 'confirm', 'back'})
        # Every bound button is dispatched, and the table is the only place that
        # names a physical button.
        self.assertEqual(set(buttons), set(self.pressed_table()))

    def test_the_client_element_budget_leaves_room_for_the_stock_hud(self):
        """23 pooled + one notice + one phase banner stay under the ceiling.

        research/panel-hud-static-audit.md §2 measures the guest copy path at
        31 elements per category per client (`HudElem_UpdateClient 0xa2b7b4`:
        count > 0x1e skips the copy), shared with the stock HUD. The panel's
        own worst case is asserted here so growth past it fails offline instead
        of silently dropping elements on the phone.
        """
        ceiling = 31
        limit = int(re.search(r'pool_limit\(\) \{ return (\d+) \+ perk_slots\(\); \}',
                              self.source).group(1))
        icons = int(re.search(r'ICON_BUDGET\(\) \{ return (\d+); \}', self.source).group(1))
        per_max = int(re.search(r'perk_max\(\) \{ return (\d+); \}', self.source).group(1))
        perk_slots = icons + 2 if icons + 2 <= per_max else per_max
        pooled = limit + perk_slots
        # The notice and the phase banner are each drawn only while the panel is
        # closed (confirmation_tick / status_set), so they are not concurrent
        # with the pool; they still share the same category when a list is shut.
        standalone = 2
        self.assertEqual(pooled, 23, 'the pooled element count moved; re-run panel_tests')
        self.assertLessEqual(pooled, ceiling, 'the panel alone exceeds the copy ceiling')
        self.assertLessEqual(max(pooled, standalone), ceiling)
        self.assertGreaterEqual(ceiling - pooled, 6,
                                'fewer than six slots left for the stock HUD: '
                                'measure its occupancy before adding elements')
        # panel_tests asserts the same number from the renderer itself.
        self.assertIn("assertEqual(result['initial']['allocations'], 23)",
                      (ROOT / 'tools/lib/panel_tests.py').read_text())

    # Scheduling remains VM-only; source guards check the event wiring.

    def test_event_dispatch_is_guarded_before_every_handle(self):
        loop = re.search(r'\npanel_loop\(token\)\s*\{(.*?)\n\}', self.source, re.S)
        self.assertIsNotNone(loop, 'panel_loop() not found')
        body = re.search(r'for \(i = 0; i < events\.size; i\+\+\)\s*\{(.*?)\n        \}',
                         loop.group(1), re.S)
        self.assertIsNotNone(body, 'per-event loop not found')
        text = body.group(1)
        self.assertIn('live(is_open(self), token, session(self))', text)
        self.assertIn('handle(self, events[i])', text)
        self.assertLess(text.index('live('), text.index('handle('))
        self.assertIn('restore_back(was_open, token, session(self))', loop.group(1))

    def test_undecided_exit_hands_control_back(self):
        # The loop also ends on death, with the panel still open: cleanup must
        # then run the caller's on_close so it can restore what it froze.
        loop = re.search(r'\npanel_loop\(token\)\s*\{(.*?)\n\}', self.source, re.S)
        self.assertIsNotNone(loop, 'panel_loop() not found')
        tail = re.search(r'was_open = is_open\(self\);(.*)', loop.group(1), re.S)
        self.assertIsNotNone(tail, 'panel_loop() does not read was_open before release')
        text = tail.group(1)
        self.assertIn('callback = self.sq_panel_back;', text)
        self.assertIn('restore_back(was_open, token, session(self))', text)
        self.assertIn('close(self)', text)
        self.assertLess(text.index('restore_back('), text.index('[[callback]](self)'),
                        'the callback must run after the HUD is destroyed')
        self.assertLess(text.index('close(self)'), text.index('[[callback]](self)'))

    def test_boundary_watcher_is_wired_only_for_lists(self):
        self.assertIn('if (mode == "list") player thread watch_boundary(player.sq_panel_session);', self.source)
        watcher = re.search(r'\nwatch_boundary\(token\)\s*\{(.*?)\n\}', self.source, re.S).group(1)
        self.assertIn('level waittill("between_round_over");', watcher)
        self.assertIn('boundary(self, token);', watcher)
        close = re.search(r'\nclose\(player\)\s*\{(.*?)\n\}', self.source, re.S).group(1)
        self.assertIn('player.sq_panel_session = session(player) + 1;', close)

    def test_layers_clear_every_observed_stock_sort(self):
        layers = {name: int(re.search(rf'layer_{name}\(\) \{{ return (\d+); \}}',
                                      self.source).group(1))
                  for name in ('back', 'body', 'front', 'notice')}
        # research/saved-games-panel.md: persistent stock range -3..21, game-over
        # background at 100 (_zm.gsc:4784), transient match-start banner at 1001
        # (_hostmigration.gsc:232/239). The map-start choice can coincide with
        # that banner, so the backdrop must sit above 1001 and not merely above 0.
        self.assertGreater(layers['back'], 1001,
                           'the backdrop must cover the stock HUD and the 1001 banner')
        self.assertLess(layers['back'], layers['body'])
        self.assertLessEqual(layers['body'], layers['front'])
        # Two elements at the same sort have no defined order (Layers comment).
        self.assertEqual(len(set(layers.values())), len(layers),
                         'no two layers may share a sort value')
        # The boundary notice can be live while the panel opens, so it must sit
        # above the panel's status line, not beside it.
        self.assertLess(layers['front'], layers['notice'])
        backdrop = re.search(r'\nbackdrop\(player\)\s*\{(.*?)\n\}', self.source, re.S).group(1)
        self.assertIn('layer_elem(player, layer_back())', backdrop)
        self.assertIn('setshader("black", 640, 480)', backdrop)

    def test_boundary_notice_yields_to_the_open_panel(self):
        tick = re.search(r'\nconfirmation_tick\(player, now\)\s*\{(.*?)\n\}',
                         self.source, re.S)
        self.assertIsNotNone(tick, 'confirmation_tick() not found in _savequit_hud.gsc')
        body = tick.group(1)
        self.assertIn('layer_notice()', body, 'the notice must use its own layer')
        self.assertIn('notice_y()', body, 'the notice must use the named placement')
        self.assertIn('is_open(player)', body,
                      'the notice must not be drawn over an open panel')
        # Fail loudly if the suppression sits after the allocation.
        self.assertLess(body.index('is_open(player)'), body.index('make(player'),
                        'the panel check must run before the element is allocated')

    def test_perk_icons_share_the_bounded_pool_and_require_a_material(self):
        self.assertRegex(self.source, r'ICON_BUDGET\(\) \{ return 8; \}')
        self.assertIn('pool_limit() { return 15 + perk_slots(); }', self.source)
        self.assertIn('if (n > perk_max()) n = perk_max()', self.source)
        build = re.search(r'\nbuild\(player\)\s*\{(.*?)\n\}', self.source, re.S).group(1)
        self.assertIn('i < perk_slots()', build)
        show = re.search(r'\nshow_inventory\(player, inv\)\s*\{(.*?)\n\}', self.source, re.S).group(1)
        self.assertIn('isdefined(perk.material) && perk.material.size', show)
        self.assertIn('e setshader(perk.material, 20, 20)', show)
        self.assertIn('individual + col < p.perks.size', show)
        self.assertNotIn('newclienthudelem', show)

    def test_spare_text_lines_drop_their_alpha(self):
        draw = re.search(r'\ndraw\(player\)\s*\{(.*?)\n\}', self.source, re.S).group(1)
        for element in ('p.title', 'p.message', 'p.prompt[i]'):
            self.assertIn('text_elem(' + element, draw)
        # Rows now come from the view model: line() produces the text, it is
        # bounded per mode, and the shared helper draws it with alpha 1.
        self.assertIn('text = scripts\\zm\\_savequit_panel::line(m, pos)', draw)
        self.assertIn('::bounded(text, 25, 3)', draw, 'choice rows must stay within their budget')
        self.assertIn('::bounded(text, 70, 1)', draw, 'list rows must stay within their budget')
        self.assertIn('text_elem(e, text, 1)', draw)
        helper = re.search(r'\ntext_elem\(e, text, alpha\)\s*\{(.*?)\n\}', self.source, re.S).group(1)
        self.assertIn('::opacity(text)', helper)

    def test_inter_round_save_is_prompted_not_written(self):
        # The boundary arms a window; only the diagnostic branch writes eagerly.
        entry = (ROOT / 'mod/main.gsc').read_text()
        watcher = re.search(r'\nsq_watch_round_boundary\(\)\s*\{(.*?)\n\}', entry, re.S)
        self.assertIsNotNone(watcher, 'sq_watch_round_boundary() not found')
        body = watcher.group(1)
        self.assertIn('level waittill( "between_round_over" );', body)
        self.assertIn('::sq_on_round_boundary_write( held )', body)
        self.assertNotIn('sq_boundary_prompt_arm', body)
        prompt = re.search(r'\nsq_watch_round_prompt\(\)\s*\{(.*?)\n\}', entry, re.S)
        self.assertIsNotNone(prompt)
        self.assertIn('level waittill( "end_of_round" );', prompt.group(1))
        self.assertNotIn('between_round_over', prompt.group(1))
        self.assertEqual(prompt.group(1).count('::sq_boundary_prompt_arm()'), 1)
        self.assertNotIn('sq_on_round_boundary_write', prompt.group(1))
        self.assertIn('if (scripts\\zm\\_savequit_main::sq_boundary_auto())', entry)
        # The 50 ms entry loop ticks the window and runs the write on a confirm.
        loop = re.search(r'\nsq_watch_entry\(\)\s*\{(.*?)\n\}', entry, re.S)
        self.assertIsNotNone(loop, 'sq_watch_entry() not found')
        poll = loop.group(1)
        self.assertIn('::sq_boundary_prompt_tick(', poll)
        self.assertIn('== 1', poll, 'a cancel (-1) must not run the write')
        self.assertLess(poll.index('::sq_boundary_prompt_tick('),
                        poll.index('::sq_on_round_boundary_begin()'))
        self.assertLess(poll.index('::sq_on_round_boundary_write( held )'),
                        poll.index('::status_tick('),
                        'the entry poll must not clear the banner it just raised')
        end = re.search(r'\nsq_watch_end_game\(\)\s*\{(.*?)\n\}', entry, re.S)
        self.assertIsNotNone(end, 'sq_watch_end_game() not found')
        self.assertIn('::sq_boundary_prompt_disarm()', end.group(1))
        self.assertLess(end.group(1).index('::sq_boundary_prompt_disarm()'),
                        end.group(1).index('::sq_on_end_game()'))
        # One frame between the banner and the freeze, on both write paths.
        self.assertEqual(entry.count('wait 0.1;'), 2)
        main = (ROOT / 'mod/_savequit_main.gsc').read_text()
        self.assertIn('"AIM + MELEE TO SAVE"', main)
        self.assertIn('"AIM + MELEE TO SAVE", "prompt"', main,
                      'the invitation is its own status kind, not "saving"')
        self.assertIn('sq_prompt_ms() { return 15000; }', main)

    def test_phase_banner_has_its_own_layer_and_yields_to_the_panel(self):
        layers = {name: int(re.search(rf'layer_{name}\(\) \{{ return (\d+); \}}',
                                      self.source).group(1))
                  for name in ('back', 'body', 'front', 'notice', 'status')}
        # "SAVING…" and "ROUND N SAVED" are live at the same time, and two
        # elements at the same sort have no defined order.
        self.assertEqual(len(set(layers.values())), len(layers),
                         'no two layers may share a sort value')
        self.assertLess(layers['notice'], layers['status'])
        status = re.search(r'\nstatus_set\(player, text, kind, until, now\)\s*\{(.*?)\n\}',
                           self.source, re.S)
        self.assertIsNotNone(status, 'status_set() not found in _savequit_hud.gsc')
        self.assertIn('is_open(player)', status.group(1),
                      'the banner must not be drawn over an open panel')
        self.assertLess(status.group(1).index('is_open(player)'),
                        status.group(1).index('status_render('),
                        'the panel check must run before anything is drawn')
        render = re.search(r'\nstatus_render\(player, now\)\s*\{(.*?)\n\}',
                           self.source, re.S)
        self.assertIsNotNone(render, 'status_render() not found in _savequit_hud.gsc')
        body = render.group(1)
        self.assertIn('layer_status()', body)
        self.assertIn('status_y()', body)
        self.assertIn('!is_open(player)', body,
                      'neither the phase nor the indicator may be drawn over an open panel')
        self.assertLess(body.index('!is_open(player)'), body.index('make(player'),
                        'the panel check must run before the element is allocated')
        # Exactly one element for the phase line and the indicator (design 6.1:
        # no new HUD element; the per-client owned maximum stays 25 of 31).
        self.assertEqual(self.source.count('player.sq_status_hud = make('), 1)
        self.assertEqual(self.source.count('newclienthudelem('), 1)
        # LOADED is green, the indicator alone light blue, running phases amber.
        self.assertIn('e.color = (0.35, 1, 0.45)', body)
        self.assertIn('if (shade == "loaded")', body)
        self.assertIn('e.color = (0.55, 0.85, 1)', body)
        self.assertIn('e.color = (1, 0.82, 0.35)', body)
        # settext only when the composed string changes.
        self.assertIn('player.sq_status_text != text', body)
        tick = re.search(r'\nstatus_tick\(player, now\)\s*\{(.*?)\n\}',
                         self.source, re.S).group(1)
        self.assertIn('_savequit_status::phase_step(', tick)
        self.assertIn('isdefined(level.sq_map_start_complete)', tick,
                      'LOADED follows the gate completion signal')
        self.assertIn('"LOADED"', tick, 'the loading phase must hand over to LOADED')
        self.assertIn('_savequit_status::loaded_hold_ms()', tick)
        # Defect E1: no button read may end the phase line.
        self.assertNotIn('pressed(', tick)
        self.assertNotIn('interacted(', self.source)
        decide = (MOD / '_savequit_status.gsc').read_text()
        self.assertIn('loaded_hold_ms() { return 2000; }', decide,
                      'the LOADED confirmation lasts two seconds')
        self.assertIn('loading_bound_ms() { return 60000; }', decide)
        # The decisions stay pure: no engine call at all.
        self.assertEqual(engine_calls(re.sub(r'"(?:\\.|[^"\\])*"', '""', decide)), set())
        # isgodmode is a release stub on both builds (design §4): never read.
        for path in MOD.glob('*.gsc'):
            self.assertNotIn('isgodmode', re.sub(r'//[^\n]*', '', path.read_text()),
                             f'{path.name} reads isgodmode')
        entry = (ROOT / 'mod/main.gsc').read_text()
        self.assertIn('_savequit_hud::status_tick', entry,
                      'the entry poll must drop the banner')
        # The release tick (which also latches the indicator's void) runs
        # before the HUD tick, so the tick that disables the invulnerability
        # is the tick that drops "(invincible)".
        loop = re.search(r'\nsq_watch_entry\(\)\s*\{(.*?)\n\}', entry, re.S).group(1)
        self.assertLess(loop.index('::sq_gate_release_tick()'), loop.index('::status_tick('))
        end = re.search(r'\nsq_watch_end_game\(\)\s*\{(.*?)\n\}', entry, re.S).group(1)
        self.assertIn('_savequit_hud::status_end(', end,
                      'end_game must drop the line: the entry loop dies with it')
        # The save banner must be on screen before the write freezes the engine.
        self.assertLess(entry.index('sq_on_round_boundary_begin'),
                        entry.index('wait 0.1'))
        self.assertLess(entry.index('wait 0.1'),
                        entry.index('sq_on_round_boundary_write'))
        integration = (ROOT / 'mod/_savequit_integration.gsc').read_text()
        self.assertIn('save_hold_ms() { return 10000; }', integration,
                      'the save banner holds ten seconds of game time')
        for relative, text in (('mod/_savequit_main.gsc', 'SAVING...'),
                               ('mod/_savequit_provider.gsc', 'LOADING...')):
            source = (ROOT / relative).read_text()
            self.assertIn('_savequit_hud::status(', source,
                          f'{relative} does not raise the phase banner')
            self.assertIn('"' + text + '"', source,
                          f'{relative} does not carry its banner text')



if __name__ == '__main__':
    unittest.main(verbosity=2)

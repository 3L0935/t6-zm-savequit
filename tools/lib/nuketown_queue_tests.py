"""Conditional queue model, not a scheduler or stock-effects emulator."""
from gsc_testkit import GSCRunner


class NuketownQueueTests(GSCRunner):
    def test_all_landed_subsets_preserve_machine_trigger_pairs(self):
        for mask in range(32):
            machines = [{'id': i, 'trigger': 'trigger' + str(i),
                         'landed': bool(mask & (1 << i))} for i in range(5)]
            result = self.run_gsc(op='nuketown_queue', machines=machines,
                                  deliveries=[0] * 6)['result']
            self.assertEqual(result['queue'], [])
            self.assertEqual(sorted(item['id'] for item in result['landed']), list(range(5)))
            delivered = [item for item in result['delivered'] if item is not None]
            self.assertEqual(len(delivered), 5 - mask.bit_count())
            self.assertEqual(len({item['id'] for item in delivered}), len(delivered))
            for item in result['landed']:
                self.assertEqual(item['trigger'], 'trigger' + str(item['id']))

    def test_invalid_index_does_not_deliver(self):
        machines = [{'id': 1, 'trigger': 'one', 'landed': False}]
        result = self.run_gsc(op='nuketown_queue', machines=machines,
                              deliveries=[-1, 1, 0, 0])['result']
        self.assertEqual(result['delivered'], [None, None, machines[0], None])

    def lifecycle(self, mask, intercept, replacement=None, stock=None):
        machines = [{'id': i, 'trigger': 'trigger' + str(i),
                     'landed': bool(mask & (1 << i))} for i in range(5)]
        return self.run_gsc(op='nuketown_lifecycle', machines=machines,
                            intercept=intercept,
                            replacement_deliveries=replacement or [],
                            stock_deliveries=stock or [])['result']

    def test_live_stock_and_replacement_actually_deliver_twice(self):
        result = self.lifecycle(1, False, [0], [1])
        events = [e for e in result['state']['events'] if e['id'] == 1]
        self.assertEqual([e['owner'] for e in events], ['replacement', 'stock'])
        self.assertEqual(result['state']['machines'][1]['landings'], 2)

    def test_interception_initializes_and_delivers_once_for_all_subsets(self):
        for mask in range(32):
            result = self.lifecycle(mask, True, [0] * 6, [0] * 6)
            state = result['state']
            self.assertEqual(result['active_owners'], ['replacement'])
            self.assertEqual(state['turn_perks_on'], 1)
            self.assertEqual(state['vehicle'], 1)
            self.assertEqual(result['replacement']['queue'], [])
            for machine in state['machines']:
                self.assertEqual(machine['trigger'], 'trigger' + str(machine['id']))
                for field in ('initialized', 'trigger_on', 'position_offset_applied',
                              'machine_notify', 'level_notify', 'landing_fx', 'vehicle_path'):
                    self.assertEqual(machine[field], 1, (mask, machine['id'], field))
                self.assertEqual(machine['landings'], 1)
                self.assertEqual(machine['blocker'], 'hidden' if machine['id'] == 0 else 'deleted')
            self.assertEqual(state['machines'][0]['revive_state'], 1)
            self.assertEqual(len(state['events']), 5)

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

    def test_old_queue_remaining_live_allows_duplicate_delivery(self):
        machines = [{'id': i, 'trigger': 'trigger' + str(i), 'landed': i == 0}
                    for i in range(5)]
        result = self.run_gsc(op='nuketown_queue', machines=machines,
                              deliveries=[0])['result']
        stock_queue = list(machines)  # Original thread was never stopped.
        self.assertEqual(result['delivered'][0]['id'], stock_queue[1]['id'])

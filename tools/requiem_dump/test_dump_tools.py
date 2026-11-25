#!/usr/bin/env python3
from pathlib import Path
import csv
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pack_chunks import pack, read_rows, write_index


class PackChunksTests(unittest.TestCase):
    def test_chunks_and_lines_include_only_exported_functions(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            rows = [
                {'entry': '0x1000', 'name': 'first', 'size': '4', 'function_file': 'functions/a.c',
                 'status': 'exported', 'error': ''},
                {'entry': '0x2000', 'name': 'missing_body', 'size': '0', 'function_file': '',
                 'status': 'no_body', 'error': ''},
                {'entry': '0x3000', 'name': 'second', 'size': '8', 'function_file': 'functions/b.c',
                 'status': 'exported', 'error': ''},
                {'entry': '0x4000', 'name': 'third', 'size': '12', 'function_file': 'functions/c.c',
                 'status': 'exported', 'error': ''},
            ]
            (root / 'functions').mkdir()
            for row, text in zip(rows, ['void first() {}\n', '', 'void second()\n{\n}\n', 'void third() {}']):
                if row['function_file']:
                    (root / row['function_file']).write_text(text, encoding='utf-8')
            with (root / '_FUNCTIONS.tsv').open('w', newline='', encoding='utf-8') as handle:
                writer = csv.DictWriter(handle, fieldnames=['entry', 'name', 'size', 'function_file', 'status', 'error'],
                                        delimiter='\t', lineterminator='\n')
                writer.writeheader()
                writer.writerows(rows)
            loaded = read_rows(root)
            self.assertEqual(pack(root, loaded, 2), 2)
            write_index(root, loaded)
            self.assertEqual([row['chunk'] for row in loaded],
                             ['chunks/chunk_0000.c', '', 'chunks/chunk_0000.c', 'chunks/chunk_0001.c'])
            for row in loaded:
                if row['status'] != 'exported':
                    continue
                lines = (root / row['chunk']).read_text(encoding='utf-8').splitlines()
                self.assertIn(row['entry'], lines[int(row['line']) - 1])
                self.assertIn(row['name'], lines[int(row['line']) - 1])


if __name__ == '__main__':
    unittest.main()

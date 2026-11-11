"""On-disk mutation run: apply each M1-M17 fragment to the real file, run the
17 named tests + the no-predicate test, record which fail, restore."""
import subprocess, sys, re
from pathlib import Path

ROOT = Path(sys.argv[1])
sys.path.insert(0, str(ROOT / 'tools/lib'))
from stock_yield_tests import MUTATIONS, FILE  # noqa: E402

path = ROOT / 'mod' / FILE
original = path.read_text()
lines = []
try:
    for case, (old, new) in MUTATIONS.items():
        assert original.count(old) == 1, case
        path.write_text(original.replace(old, new))
        done = subprocess.run([sys.executable, '-m', 'unittest', 'stock_yield_tests.StockYieldTests'],
                              cwd=ROOT / 'tools/lib', capture_output=True, text=True)
        failed = sorted(set(re.findall(r'^FAIL: (\w+)', done.stderr, re.M)))
        errors = sorted(set(re.findall(r'^ERROR: (\w+)', done.stderr, re.M)))
        lines.append(f'{case}: rc={done.returncode} failed={",".join(failed) or "-"}'
                     + (f' errors={",".join(errors)}' if errors else ''))
        print(lines[-1], flush=True)
finally:
    path.write_text(original)
done = subprocess.run([sys.executable, '-m', 'unittest', 'stock_yield_tests.StockYieldTests'],
                      cwd=ROOT / 'tools/lib', capture_output=True, text=True)
print('restored: rc=%d %s' % (done.returncode, done.stderr.strip().splitlines()[-1]))

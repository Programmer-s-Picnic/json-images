"""Compare the seven lesson programs. Usage: python compare_algorithms.py 500"""
from pathlib import Path
from time import perf_counter
import ast
import subprocess
import sys

folder = Path(__file__).resolve().parent
limit = int(sys.argv[1]) if len(sys.argv) > 1 else 500
if limit < 3:
    raise ValueError("Please choose a limit of at least 3.")
files = [
    "01_square_root.py", "02a_odd_candidates.py", "02b_odd_divisors.py",
    "03a_alternating_candidates.py", "03b_alternating_divisors.py",
    "04_stored_prime_divisors.py", "05_sieve_of_eratosthenes.py",
]
reference = None
for name in files:
    start = perf_counter()
    result = subprocess.run([sys.executable, str(folder / name), str(limit)],
                            capture_output=True, text=True, check=True)
    elapsed = perf_counter() - start
    lines = result.stdout.splitlines()
    primes = ast.literal_eval(next(line.split(": ", 1)[1] for line in lines
                                  if line.startswith("Prime numbers: ")))
    if reference is None:
        reference = primes
    assert primes == reference, f"Different result from {name}"
    print(name)
    for line in lines:
        if not line.startswith("Prime numbers:"):
            print(" ", line)
    print(f"  Wall time incl. subprocess startup/output: {elapsed:.4f} s")
print(f"Verified: all seven programs returned the same {len(reference)} primes.")

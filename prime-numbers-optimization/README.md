# The Art of Finding Prime Numbers
Learn With Champak · Programmer's Picnic

## Learning resources
- [English Classroom2 JSON](lessons/prime-numbers-optimization-english-classroom2.json)
- [Hinglish Classroom2 JSON](lessons/prime-numbers-optimization-hinglish-classroom2.json)
- [Open Classroom2 Studio](https://editor.learnwithchampak.live/classroom2/)
- [English video description](description-english.md)
- [Hinglish video description](description-hinglish.md)

## Python programs
| File | Purpose |
|---|---|
| [00_factor_pairs.py](programs/00_factor_pairs.py) | Exact divisions of 36 and 48; new and reversed factor pairs |
| [01_square_root.py](programs/01_square_root.py) | V1 — trial division up to the square root |
| [02a_odd_candidates.py](programs/02a_odd_candidates.py) | V2A — optimize the outer loop |
| [02b_odd_divisors.py](programs/02b_odd_divisors.py) | V2B — optimize the inner loop |
| [03a_alternating_candidates.py](programs/03a_alternating_candidates.py) | V3A — alternating +2/+4 candidate increments |
| [03b_alternating_divisors.py](programs/03b_alternating_divisors.py) | V3B — alternating +2/+4 divisors |
| [04_stored_prime_divisors.py](programs/04_stored_prime_divisors.py) | V4 — only previously found primes as divisors |
| [05_sieve_of_eratosthenes.py](programs/05_sieve_of_eratosthenes.py) | V5 — mark composite multiples |
| [compare_algorithms.py](programs/compare_algorithms.py) | Run all seven, check identical lists, compare counted work and subprocess wall time |

From the programs folder:
```sh
python 00_factor_pairs.py
python 01_square_root.py
python 04_stored_prime_divisors.py 1000
python compare_algorithms.py 500
```
Each algorithm defaults to 500 and accepts an optional integer upper limit (at least 3). No third-party packages are needed. The seven scripts use the same algorithms as the classroom; standalone versions additionally print the prime list and take an optional command-line limit.

## Why the square root?
36: 2×18, 3×12, 4×9, 6×6; then 9×4, 12×3, 18×2 repeat prior pairs.
48: 2×24, 3×16, 4×12, 6×8; then 8×6, 12×4, 16×3, 24×2 repeat prior pairs.

A composite number has a prime divisor at or below its square root. Test with `d*d <= n`, including the square root itself for perfect squares.

## Verified results at 500
| Version | Outer iterations | Remainder tests | Total |
|---|---:|---:|---:|
| V1 | 499 | 2113 | 2612 |
| V2A | 249 | 1864 | 2113 |
| V2B | 249 | 907 | 1156 |
| V3A | 166 | 825 | 991 |
| V3B | 166 | 502 | 668 |
| V4 | 166 | 502 | 668 |

All seven programs return 95 primes. The sieve performs 656 marking attempts, a distinct metric from remainder tests. Counted steps are not the number of all Python operations. The benchmark's subprocess wall time includes interpreter startup and captured output.

## Practice
1. List factor pairs for an arbitrary natural number; mark the first repeated pair.
2. Modify the program to print only the unique factor pairs.
3. Compare all seven versions for 1,000, 10,000 and 100,000.
4. Find twin primes and the largest gap between consecutive primes.
5. Animate the sieve.
6. Investigate removing multiples of 5 from candidate generation.

All seven programs were tested locally for limits 3, 4, 36, 48, 500, 1,000 and 10,000; outputs were verified identical. Classroom2 real Python actions were also executed locally with their expected outputs and trace event budgets verified. Browser playback is not yet end-to-end tested.

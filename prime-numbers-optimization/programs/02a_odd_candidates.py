# Learn With Champak — The Art of Finding Prime Numbers
# By default, find primes from 2 to 500.
# Optional: python 02a_odd_candidates.py 1000
import sys

limit = int(sys.argv[1]) if len(sys.argv) > 1 else 500
if limit < 3:
    raise ValueError("Please choose a limit of at least 3.")
primes = [2]
outer_steps = 0
inner_steps = 0

for n in range(3, limit + 1, 2):
    outer_steps += 1
    is_prime = True
    d = 2

    while d * d <= n:
        inner_steps += 1
        if n % d == 0:
            is_prime = False
            break
        d += 1

    if is_prime:
        primes.append(n)

print("Prime count:", len(primes))
print("Outer steps:", outer_steps)
print("Inner steps:", inner_steps)
print("Total steps:", outer_steps + inner_steps)
print("Prime numbers:", primes)

# Learn With Champak — The Art of Finding Prime Numbers
# By default, find primes from 2 to 500.
# Optional: python 05_sieve_of_eratosthenes.py 1000
import sys

limit = int(sys.argv[1]) if len(sys.argv) > 1 else 500
if limit < 3:
    raise ValueError("Please choose a limit of at least 3.")
is_prime = [True] * (limit + 1)
is_prime[0] = False
is_prime[1] = False
marking_steps = 0

p = 2
while p * p <= limit:
    if is_prime[p]:
        for n in range(p * p, limit + 1, p):
            marking_steps += 1
            is_prime[n] = False
    p += 1

primes = []
for n in range(2, limit + 1):
    if is_prime[n]:
        primes.append(n)

print("Prime count:", len(primes))
print("Marking attempts:", marking_steps)
print("Prime numbers:", primes)

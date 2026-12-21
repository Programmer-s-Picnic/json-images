# Learn With Champak — The Art of Finding Prime Numbers
# By default, find primes from 2 to 500.
# Optional: python 04_stored_prime_divisors.py 1000
import sys

limit = int(sys.argv[1]) if len(sys.argv) > 1 else 500
if limit < 3:
    raise ValueError("Please choose a limit of at least 3.")
primes = [2, 3]
outer_steps = 0
inner_steps = 0
n = 5
t = 2

while n <= limit:
    outer_steps += 1
    is_prime = True

    for i in range(2, len(primes)):
        d = primes[i]
        if d * d > n:
            break
        inner_steps += 1
        if n % d == 0:
            is_prime = False
            break

    if is_prime:
        primes.append(n)

    n += t
    t = 6 - t

print("Prime count:", len(primes))
print("Outer steps:", outer_steps)
print("Inner steps:", inner_steps)
print("Total steps:", outer_steps + inner_steps)
print("Prime numbers:", primes)

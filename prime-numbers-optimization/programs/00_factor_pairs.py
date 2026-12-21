# Show exact divisions in order. 1 and n are omitted.
for n in (36, 48):
    print("Number:", n)
    for d in range(2, n):
        if n % d == 0:
            q = n // d
            label = "new pair" if d*d <= n else "repeated pair"
            print(f"{n} / {d} = {q}: {d} x {q} ({label})")
    print()

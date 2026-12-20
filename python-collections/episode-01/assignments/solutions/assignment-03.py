n = int(input())
a = []
for i in range(n):
    a.append(int(input()))
passed = 0
for m in a:
    if m >= 40:
        passed = passed + 1
print(passed)
print(len(a) - passed)

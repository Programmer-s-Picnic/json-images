n = int(input())
a = []
for i in range(n):
    a.append(int(input()))
total = 0
for x in a:
    total = total + x
if len(a) > 0:
    print(total)
    print(total / len(a))
else:
    print("No values")

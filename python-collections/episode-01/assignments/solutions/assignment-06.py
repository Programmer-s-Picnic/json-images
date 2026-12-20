n = int(input())
marks = []
for i in range(n):
    marks.append(int(input()))
total = 0
passed = 0
for m in marks:
    total = total + m
    if m >= 40:
        passed = passed + 1
if len(marks) > 0:
    print("Total:", total)
    print("Average:", total / len(marks))
    print("Passed:", passed)
    print("Failed:", len(marks) - passed)
else:
    print("No marks entered")

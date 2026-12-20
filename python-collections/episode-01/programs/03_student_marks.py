n = int(input())
marks = []
for i in range(n):
    m = int(input())
    marks.append(m)
print(marks)
total = 0
for m in marks:
    total = total + m
if len(marks) > 0:
    print("Total:", total)
    print("Average:", total / len(marks))
else:
    print("No marks entered")

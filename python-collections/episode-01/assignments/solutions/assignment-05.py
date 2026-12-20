marks = {101: 75, 102: 82, 103: 91}
roll = int(input())
if roll in marks:
    print(marks[roll])
else:
    print("Not found")

class Cart:
    def __init__(self):
        self.items = {}
    def add(self, code, quantity):
        self.items[code] = self.items.get(code, 0) + quantity
a, b = Cart(), Cart()
a.add("M01",int(input()))
b.add("M01",int(input()))
print(a.items["M01"]*30,b.items["M01"]*30)

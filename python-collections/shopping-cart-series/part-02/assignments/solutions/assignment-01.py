class Product:
    def __init__(self, code, name, price):
        self.code, self.name, self.price = code, name, price
    def details(self):
        return self.name + " Rs " + str(self.price)
p = Product(input(), input(), int(input()))
print(p.code, p.name, p.price)

class Product:
    def __init__(self, code, name, price):
        self.code = code
        self.name = name
        self.price = price

milk = Product("M01", "Milk", 30)
bread = Product("B01", "Bread", 40)
print(milk.name)
print(bread.price)

class Product:
    def __init__(self, code, name, price):
        if not isinstance(code, str) or not code or not isinstance(name, str) or not name:
            raise ValueError("Code and name are required")
        if type(price) is not int or price < 0:
            raise ValueError("Price must be a nonnegative whole rupee amount")
        self.code = code
        self.name = name
        self.price = price

    def details(self):
        return f"{self.code} {self.name} Rs {self.price}"

milk = Product("M01", "Milk", 30)
bread = Product("B01", "Bread", 40)
print(milk.details())
print(bread.details())

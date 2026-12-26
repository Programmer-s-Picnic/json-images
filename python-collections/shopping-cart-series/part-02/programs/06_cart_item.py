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


class CartItem:
    def __init__(self, product, quantity):
        if type(quantity) is not int or quantity <= 0:
            raise ValueError("Quantity must be a positive integer")
        self.product = product
        self.quantity = quantity

    def amount(self):
        return self.product.price * self.quantity

milk = Product("M01", "Milk", 30)
item = CartItem(milk, 2)
print(item.amount())

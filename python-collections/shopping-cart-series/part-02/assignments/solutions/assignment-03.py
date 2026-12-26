class Product:
    def __init__(self, code, name, price):
        self.code, self.name, self.price = code, name, price
    def details(self):
        return self.name + " Rs " + str(self.price)
class CartItem:
    def __init__(self, product, quantity):
        self.product, self.quantity = product, quantity
    def amount(self):
        return self.product.price * self.quantity
price, qty = int(input()), int(input())
item = CartItem(Product("X","Item",price),qty)
print(item.amount())

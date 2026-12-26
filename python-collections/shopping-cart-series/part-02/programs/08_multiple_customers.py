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


class ProductCatalogue:
    def __init__(self):
        self.products = {}

    def add_product(self, product):
        if product.code in self.products:
            return False
        self.products[product.code] = product
        return True

    def find(self, code):
        return self.products.get(code)

    def display(self):
        for product in self.products.values():
            print(product.details())


class CartItem:
    def __init__(self, product, quantity):
        if type(quantity) is not int or quantity <= 0:
            raise ValueError("Quantity must be a positive integer")
        self.product = product
        self.quantity = quantity

    def amount(self):
        return self.product.price * self.quantity


class ShoppingCart:
    def __init__(self, catalogue):
        self.catalogue = catalogue
        self.items = {}

    def add_item(self, code, quantity=1):
        product = self.catalogue.find(code)
        if product is None or type(quantity) is not int or quantity <= 0:
            return False
        if code in self.items:
            self.items[code].quantity += quantity
        else:
            self.items[code] = CartItem(product, quantity)
        return True

    def set_quantity(self, code, quantity):
        if self.catalogue.find(code) is None or type(quantity) is not int or quantity < 0:
            return False
        if quantity == 0:
            self.items.pop(code, None)
        else:
            self.items[code] = CartItem(self.catalogue.find(code), quantity)
        return True

    def total(self):
        amount = 0
        for item in self.items.values():
            amount += item.amount()
        return amount

    def show_bill(self):
        print("Product | Qty | Price | Amount")
        for item in self.items.values():
            print(f"{item.product.name} | {item.quantity} | {item.product.price} | {item.amount()}")
        print("Total: Rs", self.total())


def make_catalogue():
    catalogue = ProductCatalogue()
    for code, name, price in [("M01", "Milk", 30), ("B01", "Bread", 40),
                              ("T01", "Butter", 55), ("E01", "Eggs", 60)]:
        catalogue.add_product(Product(code, name, price))
    return catalogue

catalogue = make_catalogue()
anita_cart = ShoppingCart(catalogue)
basanti_cart = ShoppingCart(catalogue)
anita_cart.add_item("M01", 2)
anita_cart.add_item("B01")
basanti_cart.add_item("T01")
basanti_cart.add_item("E01")
print("Anita:", anita_cart.total())
print("Basanti:", basanti_cart.total())
anita_cart.set_quantity("M01", 0)
print("Anita after removal:", anita_cart.total())
print("Basanti unchanged:", basanti_cart.total())

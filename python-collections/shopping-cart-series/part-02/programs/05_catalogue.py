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


def make_catalogue():
    catalogue = ProductCatalogue()
    for code, name, price in [("M01", "Milk", 30), ("B01", "Bread", 40),
                              ("T01", "Butter", 55), ("E01", "Eggs", 60)]:
        catalogue.add_product(Product(code, name, price))
    return catalogue

catalogue = make_catalogue()
catalogue.display()
print("Lookup:", catalogue.find("B01").details())
print("Missing:", catalogue.find("X99"))
print("Duplicate accepted:", catalogue.add_product(Product("M01", "Milk", 30)))

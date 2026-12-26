"""Easy Mandi Mini V2: Product, ProductCatalogue, CartItem and ShoppingCart."""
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


def recommend(cart, past_baskets):
    """Return matching-basket count and co-purchase counts; use synthetic examples."""
    if not cart.items:
        return 0, {}
    counts = {}
    matched = 0
    for basket in past_baskets:
        if all(code in basket for code in cart.items):
            matched += 1
            # Count each candidate only once per basket.
            for code in dict.fromkeys(basket):
                if code not in cart.items and cart.catalogue.find(code) is not None:
                    counts[code] = counts.get(code, 0) + 1
    # Descending evidence, product code breaks ties deterministically.
    return matched, dict(sorted(counts.items(), key=lambda pair: (-pair[1], pair[0])))


def make_catalogue():
    catalogue = ProductCatalogue()
    for code, name, price in [("M01", "Milk", 30), ("B01", "Bread", 40),
                              ("T01", "Butter", 55), ("E01", "Eggs", 60)]:
        catalogue.add_product(Product(code, name, price))
    return catalogue


PAST_BASKETS = [
    ("M01", "B01", "T01"),
    ("M01", "B01", "T01"),
    ("M01", "B01", "E01"),
    ("B01", "T01"),
]


def main():
    catalogue = make_catalogue()
    carts = {"Anita": ShoppingCart(catalogue), "Basanti": ShoppingCart(catalogue)}
    customer = "Anita"
    print("Easy Mandi Mini V2")
    catalogue.display()
    while True:
        cart = carts[customer]
        print("Customer:", customer)
        print("A Add | Q Set quantity | B Bill | S Switch | R Recommend | L Catalogue | X Exit")
        choice = input().strip().upper()
        if choice == "X":
            print("Bye. Carts were not saved.")
            break
        if choice == "S":
            customer = "Basanti" if customer == "Anita" else "Anita"
        elif choice == "B":
            cart.show_bill()
        elif choice == "L":
            catalogue.display()
        elif choice == "R":
            matched, counts = recommend(cart, PAST_BASKETS)
            if not counts:
                print("No recommendation from the sample baskets.")
            else:
                for code, count in counts.items():
                    print(catalogue.find(code).name, count, "of", matched, "matching baskets")
        elif choice in ("A", "Q"):
            print("Product code:")
            code = input().strip().upper()
            print("Quantity:")
            try:
                quantity = int(input())
            except ValueError:
                print("Enter an integer.")
                continue
            ok = cart.add_item(code, quantity) if choice == "A" else cart.set_quantity(code, quantity)
            print("Updated." if ok else "Invalid code or quantity.")
        else:
            print("Invalid menu option.")


if __name__ == "__main__":
    main()

"""Part 1: list, tuple and dictionary. Whole rupees; single customer; RAM only."""
PRODUCTS = {
    "M01": ("Milk", 30),
    "B01": ("Bread", 40),
    "T01": ("Butter", 55),
    "E01": ("Eggs", 60)
}

def add_item(cart, code, quantity=1):
    if code not in PRODUCTS or type(quantity) is not int or quantity <= 0:
        return False
    cart[code] = cart.get(code, 0) + quantity
    return True

def set_quantity(cart, code, quantity):
    if code not in PRODUCTS or type(quantity) is not int or quantity < 0:
        return False
    if quantity == 0:
        cart.pop(code, None)
    else:
        cart[code] = quantity
    return True

def total(cart):
    amount = 0
    for code, quantity in cart.items():
        amount += PRODUCTS[code][1] * quantity
    return amount

def show_bill(cart):
    print("Product | Qty | Price | Amount")
    for code, quantity in cart.items():
        name, price = PRODUCTS[code]
        print(f"{name} | {quantity} | {price} | {price * quantity}")
    print("Total: Rs", total(cart))

def main():
    cart = {}
    print("Easy Mandi Mini")
    for code, (name, price) in PRODUCTS.items():
        print(code, name, "Rs", price)
    while True:
        print("A Add | Q Set quantity (0 removes) | B Bill | X Exit")
        choice = input().strip().upper()
        if choice == "X":
            print("Bye. Cart was not saved.")
            break
        if choice == "B":
            show_bill(cart)
        elif choice in ("A", "Q"):
            print("Product code:")
            code = input().strip().upper()
            print("Quantity:")
            try:
                quantity = int(input())
            except ValueError:
                print("Enter an integer.")
                continue
            if choice == "A":
                ok = add_item(cart, code, quantity)
            else:
                ok = set_quantity(cart, code, quantity)
            print("Updated." if ok else "Invalid code or quantity.")
        else:
            print("Invalid menu option.")

if __name__ == "__main__":
    main()

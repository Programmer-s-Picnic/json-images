"""Learn With Champak — Easy Mandi Mini (educational, offline simulation).

All prices are whole Indian rupees. Stock, orders and learned baskets are
session-local. No real payments, personal data, network calls or paid AI APIs.
"""

CATALOGUE = {
    "M01": ("Milk, 500 ml", 30, "Dairy"),
    "B01": ("Bread, 400 g", 40, "Bakery"),
    "T01": ("Butter, 100 g", 55, "Dairy"),
    "E01": ("Eggs, 6 pcs", 60, "Grocery"),
    "R01": ("Rice, 1 kg", 70, "Grocery"),
    "J01": ("Jam, 200 g", 85, "Grocery"),
    "A01": ("Apples, 1 kg", 120, "Fruit"),
}

INITIAL_STOCK = {
    "M01": 12, "B01": 8, "T01": 5, "E01": 6,
    "R01": 10, "J01": 4, "A01": 0,
}

# Synthetic baskets for teaching, not data from real customers.
DEMO_BASKETS = (
    ("M01", "B01", "T01"),
    ("M01", "B01", "T01"),
    ("M01", "B01", "E01"),
    ("M01", "E01", "R01"),
    ("B01", "J01"),
    ("R01", "E01"),
)


def set_quantity(cart, catalogue, stock, code, quantity):
    """Set a quantity; zero removes the item. No stock changes here."""
    if code not in catalogue:
        raise ValueError("Unknown product code.")
    if type(quantity) is not int or quantity < 0:
        raise ValueError("Quantity must be a non-negative whole number.")
    if quantity > stock.get(code, 0):
        raise ValueError("Not enough stock.")
    if quantity == 0:
        cart.pop(code, None)
    else:
        cart[code] = quantity


def add_item(cart, catalogue, stock, code, quantity=1):
    """Repeated additions accumulate quantities under one key."""
    if type(quantity) is not int or quantity <= 0:
        raise ValueError("Addition must be a positive whole number.")
    set_quantity(cart, catalogue, stock, code, cart.get(code, 0) + quantity)


def cart_lines(cart, catalogue):
    """Immutable receipt-style line snapshots: (code, name, price, qty)."""
    return tuple(
        (code, catalogue[code][0], catalogue[code][1], quantity)
        for code, quantity in cart.items()
    )


def bill_total(lines):
    return sum(price * quantity for code, name, price, quantity in lines)


def checkout(cart, catalogue, stock, receipts, past_baskets):
    """Validate the whole order before making any changes."""
    if not cart:
        raise ValueError("Your cart is empty.")

    for code, quantity in cart.items():
        if code not in catalogue:
            raise ValueError("Unknown product code.")
        if type(quantity) is not int or quantity <= 0:
            raise ValueError("Invalid cart quantity.")
        if quantity > stock.get(code, 0):
            raise ValueError("Not enough stock for " + code + ".")

    lines = cart_lines(cart, catalogue)
    order_id = len(receipts) + 1
    total = bill_total(lines)
    receipt = (order_id, lines, total)

    for code, quantity in cart.items():
        stock[code] -= quantity

    receipts.append(receipt)
    past_baskets.append(tuple(cart))
    cart.clear()
    return receipt


def recommend(cart, catalogue, stock, past_baskets, limit=3):
    """Rank eligible products by observed co-occurrence.

    Match complete current product sets (quantities deliberately ignored).
    Count each candidate at most once per historical basket.
    Return (product code, number containing candidate, matched baskets).
    No matching history = no recommendation; no fabricated prediction.
    """
    if limit <= 0:
        return []

    selected = set(cart)
    if not selected:
        return []

    counts = {}
    matched = 0
    for basket in past_baskets:
        unique = set(basket)
        if selected <= unique:
            matched += 1
            for code in unique - selected:
                if code in catalogue and stock.get(code, 0) > 0:
                    counts[code] = counts.get(code, 0) + 1

    ranking = sorted(counts.items(), key=lambda pair: (-pair[1], pair[0]))
    return [(code, count, matched) for code, count in ranking[:limit]]


def show_catalogue(catalogue, stock):
    categories = sorted({record[2] for record in catalogue.values()})
    print("\nCategories:", ", ".join(categories))
    print(f"{'Code':<6} {'Product':<21} {'Price (Rs)':>10} {'Stock':>6}")
    for code, (name, price, category) in catalogue.items():
        print(f"{code:<6} {name:<21} {price:>10} {stock.get(code, 0):>6}")


def show_cart(cart, catalogue):
    lines = cart_lines(cart, catalogue)
    if not lines:
        print("\nYour cart is empty.")
        return
    print("\nYOUR CART")
    print(f"{'Product':<21} {'Qty':>5} {'Price':>8} {'Amount':>8}")
    for code, name, price, quantity in lines:
        print(f"{name:<21} {quantity:>5} {price:>8} {price * quantity:>8}")
    print("Total: Rs", bill_total(lines))


def show_receipt(receipt):
    order_id, lines, total = receipt
    print(f"\nORDER #{order_id:03d}")
    for code, name, price, quantity in lines:
        print(f"{name}: {quantity} x Rs {price} = Rs {price * quantity}")
    print("Total: Rs", total)


def read_quantity(prompt):
    try:
        return int(input(prompt))
    except ValueError as exc:
        raise ValueError("Enter a whole number.") from exc


def main():
    catalogue = dict(CATALOGUE)
    stock = dict(INITIAL_STOCK)
    cart = {}
    receipts = []
    past_baskets = list(DEMO_BASKETS)

    print("EASY MANDI MINI — Learn With Champak")
    print("Educational checkout only. No actual purchase.")

    while True:
        print("\n1 Catalogue  2 Add item  3 Change/remove quantity")
        print("4 View cart  5 Recommendations  6 Checkout")
        print("7 Order history  0 Exit")
        try:
            choice = input("Choose: ").strip()
            if choice == "0":
                print("Thank you for shopping!")
                break
            elif choice == "1":
                show_catalogue(catalogue, stock)
            elif choice == "2":
                code = input("Product code: ").strip().upper()
                quantity = read_quantity("Quantity: ")
                add_item(cart, catalogue, stock, code, quantity)
                print("Added.")
            elif choice == "3":
                code = input("Product code: ").strip().upper()
                if code not in cart:
                    raise ValueError("This product is not in your cart.")
                quantity = read_quantity("New quantity (0 removes): ")
                set_quantity(cart, catalogue, stock, code, quantity)
                print("Cart updated.")
            elif choice == "4":
                show_cart(cart, catalogue)
            elif choice == "5":
                suggestions = recommend(cart, catalogue, stock, past_baskets)
                if not suggestions:
                    print("Not enough relevant basket history for a suggestion.")
                else:
                    print("Suggestions from observed matching baskets:")
                    for code, count, matched in suggestions:
                        name, price, category = catalogue[code]
                        print(f"{code} {name}: Rs {price} — {count}/{matched} matching baskets")
            elif choice == "6":
                show_cart(cart, catalogue)
                if cart and input("Confirm demo checkout (yes/no)? ").strip().lower() == "yes":
                    receipt = checkout(cart, catalogue, stock, receipts, past_baskets)
                    show_receipt(receipt)
                    print("Stock updated. Cart cleared. Basket saved for learning.")
                elif cart:
                    print("Checkout cancelled.")
            elif choice == "7":
                if not receipts:
                    print("No completed orders in this session.")
                for receipt in receipts:
                    show_receipt(receipt)
            else:
                print("Choose a listed menu option.")
        except ValueError as exc:
            print("Error:", exc)
        except (EOFError, KeyboardInterrupt):
            print("\nGoodbye.")
            break


if __name__ == "__main__":
    main()

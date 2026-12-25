# Step 8: validate first, then change inventory. Keep a receipt snapshot.
catalogue = {"M01": ("Milk", 30), "B01": ("Bread", 40)}
stock = {"M01": 5, "B01": 3}
cart = {"M01": 2, "B01": 1}
history = []

can_checkout = True
for code, quantity in cart.items():
    if code not in catalogue or quantity <= 0 or quantity > stock.get(code, 0):
        can_checkout = False

if cart and can_checkout:
    lines = []
    total = 0

    for code, quantity in cart.items():
        name, price = catalogue[code]
        lines.append((code, name, price, quantity))
        total += price * quantity

    receipt = (tuple(lines), total)

    for code, quantity in cart.items():
        stock[code] -= quantity

    history.append(receipt)
    cart.clear()

    print("Receipt:", receipt)
    print("Total: Rs", total)
    print("Remaining stock:", stock)
    print("Cart after checkout:", cart)
else:
    print("Checkout rejected; stock and cart remain unchanged.")

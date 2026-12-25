# Step 6: a dictionary stores product code -> quantity.
catalogue = {"M01": ("Milk", 30), "B01": ("Bread", 40)}
cart = {}

# Convert repeated additions into quantities.
for code in ["M01", "B01", "M01"]:
    cart[code] = cart.get(code, 0) + 1

print("Initial cart:", cart)

# Remove one unit of milk, without leaving a zero-quantity entry.
cart["M01"] = cart["M01"] - 1
if cart["M01"] == 0:
    del cart["M01"]

total = 0
for code, quantity in cart.items():
    name, price = catalogue[code]
    amount = price * quantity
    total += amount
    print(name, quantity, "x", price, "=", amount)

print("Total: Rs", total)

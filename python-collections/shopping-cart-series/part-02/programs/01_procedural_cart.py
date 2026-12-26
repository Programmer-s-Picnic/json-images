products = {"M01": ("Milk", 30), "B01": ("Bread", 40)}
cart = {"M01": 2, "B01": 1}
total = 0
for code, quantity in cart.items():
    name, price = products[code]
    total += price * quantity
print("Total:", total)

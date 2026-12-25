products = {"M01": ("Milk", 30), "B01": ("Bread", 40)}
cart = {"M01": 2, "B01": 1}
total = 0
for code, quantity in cart.items():
    name, price = products[code]
    amount = price * quantity
    print(name, quantity, price, amount)
    total += amount
print("Total:", total)

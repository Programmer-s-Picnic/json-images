products = {"M01": ("Milk", 30), "B01": ("Bread", 40)}
cart = ["M01", "B01", "M01"]
total = 0
for code in cart:
    name, price = products[code]
    total += price
    print(name, price, total)
print("Total:", total)

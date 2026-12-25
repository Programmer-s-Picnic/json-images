cart = ["Milk", "Bread"]
cart.append("Milk")
print(cart)
print(cart[0], cart[-1])
print("Units:", len(cart))
print("Milk:", cart.count("Milk"))
for item in cart:
    print(item)

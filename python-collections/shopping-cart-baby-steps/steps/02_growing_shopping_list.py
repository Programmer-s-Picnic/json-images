# Step 2: the program does not need to know the number of items.
cart = []

while True:
    item = input("Item (or done): ").strip()

    if item.lower() == "done":
        break

    if item:
        cart.append(item)

print("Your shopping list:")
for i in range(len(cart)):
    print(i + 1, cart[i])

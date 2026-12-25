cart = []
while True:
    item = input("Item (done to stop): ").strip()
    if item.lower() == "done":
        break
    if item:
        cart.append(item)
for i, item in enumerate(cart, 1):
    print(i, item)
print("Units:", len(cart))

cart = {}
for code in ["M01", "B01", "M01"]:
    cart[code] = cart.get(code, 0) + 1
    print(cart)
cart["M01"] -= 1
if cart["M01"] == 0:
    del cart["M01"]
print(cart)

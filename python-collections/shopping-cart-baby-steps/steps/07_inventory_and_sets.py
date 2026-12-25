# Step 7: distinguish requested products, available products, and shortages.
catalogue = {
    "M01": ("Milk", 30, "Dairy"),
    "B01": ("Bread", 40, "Bakery"),
    "T01": ("Butter", 55, "Dairy"),
}
stock = {"M01": 4, "B01": 0, "T01": 2}
cart = {"M01": 2, "B01": 1, "T01": 3}

categories = set()
for name, price, category in catalogue.values():
    categories.add(category)

available = set()
for code, quantity in stock.items():
    if quantity > 0:
        available.add(code)

requested = set(cart)
print("Categories:", sorted(categories))
print("Available products:", sorted(available))
print("Entirely unavailable:", sorted(requested - available))

# Set membership alone cannot detect insufficient quantity.
shortages = []
for code, quantity in cart.items():
    if quantity > stock.get(code, 0):
        shortages.append(code)

print("Insufficient quantity:", sorted(shortages))

# Step 5: the product code becomes a unique key.
catalogue = {
    "M01": ("Milk", 30, "Dairy"),
    "B01": ("Bread", 40, "Bakery"),
    "T01": ("Butter", 55, "Dairy"),
}

cart = ["M01", "B01", "M01"]
total = 0

for code in cart:
    if code in catalogue:
        name, price, category = catalogue[code]
        print(name, price)
        total = total + price

print("Total: Rs", total)

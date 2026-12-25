# Step 4: a product record has a fixed field order.
# (product code, name, price in whole rupees, category)
products = [
    ("M01", "Milk", 30, "Dairy"),
    ("B01", "Bread", 40, "Bakery"),
    ("T01", "Butter", 55, "Dairy"),
]

print("Code  Product  Price  Category")
for code, name, price, category in products:
    print(code, name, price, category)

# The first product's price:
print("Milk price:", products[0][2])

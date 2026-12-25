products = {
    "M01": ("Milk", 30),
    "B01": ("Bread", 40),
    "T01": ("Butter", 55),
    "E01": ("Eggs", 60)
}
name, price = products["B01"]
print(name, price)
print(products.get("X99", "Not found"))

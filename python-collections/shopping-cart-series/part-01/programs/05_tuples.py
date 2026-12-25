products = [
    ("M01", "Milk", 30),
    ("B01", "Bread", 40),
    ("T01", "Butter", 55),
    ("E01", "Eggs", 60)
]
for code, name, price in products:
    print(code, name, price)
for code, name, price in products:
    if code == "B01":
        print("Found:", name, price)
        break

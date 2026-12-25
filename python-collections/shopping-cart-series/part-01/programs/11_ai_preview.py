"""Tiny data-driven recommendation preview; no external AI or real customer data."""
products = {"M01": "Milk", "B01": "Bread", "T01": "Butter", "E01": "Eggs"}
past = [
    ("M01", "B01", "T01"),
    ("M01", "B01", "T01"),
    ("M01", "B01", "E01"),
    ("B01", "T01")
]
cart = {"M01": 2, "B01": 1}
counts = {}
matched = 0
for basket in past:
    if "M01" in basket and "B01" in basket:
        matched += 1
        for code in basket:
            if code not in cart:
                counts[code] = counts.get(code, 0) + 1
for code in counts:
    print(products[code], counts[code], "of", matched)

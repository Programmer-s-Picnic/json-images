# Step 9: a simple data-derived recommendation, not an LLM.
past_baskets = [
    ("M01", "B01", "T01"),
    ("M01", "B01", "T01"),
    ("M01", "B01", "E01"),
    ("B01", "J01"),
]

current = {"M01": 1, "B01": 2}
selected = set(current)
counts = {}
matched = 0

for basket in past_baskets:
    unique = set(basket)

    if selected and selected <= unique:
        matched += 1

        for code in unique - selected:
            counts[code] = counts.get(code, 0) + 1

# Sort by descending count, then ascending product code for ties.
ranking = sorted(counts.items(), key=lambda pair: (-pair[1], pair[0]))

print("Matching historical baskets:", matched)
for code, count in ranking:
    print(code, "appeared in", count, "of", matched, "matching baskets")

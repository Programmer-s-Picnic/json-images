past=[("M01","B01","T01"),("M01","B01","T01"),("M01","B01","E01"),("B01","T01")]
code=input()
counts={}
for basket in past:
    if code in basket:
        for other in dict.fromkeys(basket):
            if other!=code:
                counts[other]=counts.get(other,0)+1
if not counts:
    print("None")
else:
    for other in sorted(counts):
        print(other,counts[other])

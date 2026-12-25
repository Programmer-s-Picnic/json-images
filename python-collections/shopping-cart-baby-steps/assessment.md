# Assessment questions

## Code to output
1. `cart = ["Milk", "Bread", "Milk"]; print(len(cart))`
2. `cart = ["Milk", "Bread", "Milk"]; print(len(set(cart)))`
3. `cart = []; cart.append("Milk"); cart.append("Bread"); print(cart[1])`
4. `p = ("Milk", 30, "Dairy"); print(p[1])`
5. `c = {"M01": ("Milk", 30)}; print(c["M01"][1])`
6. `cart = {"M01": 2}; cart["M01"] = cart.get("M01", 0) + 1; print(cart["M01"])`
7. `cart = {"M01": 1}; cart.pop("M01"); print(len(cart))`
8. `print("B01" in {"M01": 2})`
9. `print(sorted({"M01", "B01"} - {"M01"}))`
10. `price = 30; qty = 2; print(price * qty + 40)`

## Output to code
For each, write the shortest clear Python program using collections (not just print the given answer).
1. Given a cart of 3 unit entries, display 3.
2. Given Milk, Bread, Milk, display 2 distinct products.
3. Given tuple ("Milk", 30), display 30.
4. Given a price dictionary, display 40 for code B01.
5. Given quantity M01: 2, add one unit and print 3.
6. Given cart M01:1 and B01:1, remove M01 and display remaining dictionary.
7. Given requested M01, B01 and available M01, display missing B01.
8. Given prices M01:30, B01:40 and quantities M01:2, B01:1, display 100.
9. Given two identical basket tuples Milk/Bread, count Bread in 2 baskets without counting duplicate occurrences inside a basket.
10. Given an empty basket or no matched historical basket, print "No recommendation".

## Answer key (code to output)
1. 3
2. 2
3. Bread
4. 30
5. 30
6. 3
7. 0
8. False
9. ['B01']
10. 100

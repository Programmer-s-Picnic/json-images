# Easy Mandi Mini — Build an intelligent shopping cart in baby steps

Learn With Champak | Python Collections & AI flagship project

**The promise:** Start with three items in a list. Finish with an intelligent shopping cart that calculates a bill, checks inventory, creates an order and learns which products are purchased together.

## Run it

Requires Python 3. No packages, accounts, internet, API keys or installation beyond Python.

```bash
python shopping_cart.py
```

The menu supports product catalogue, add items, change quantity (zero removes), view cart and total, recommendations, simulated checkout, and order history. Use product codes M01 (milk), B01 (bread), T01 (butter), E01 (eggs), R01 (rice), J01 (jam), A01 (apples; deliberately unavailable).

Run any step separately, e.g.:

```bash
python steps/01_first_shopping_list.py
python steps/02_growing_shopping_list.py
python -m unittest discover -s tests -v
```

The second step asks for item names until you enter done. All other step programs use fixed illustrative data.

## The classroom journey

Start with a picture: Anita takes milk and bread from a grocery shelf. Champuter adds another milk. Ask whether there are two *different products* or three *units of goods*. Show the physical basket before typing any code.

Then state the outcome: a student who has learned only variables, conditions and loops should be able to understand how each collection is introduced because a requirement demands it. Do not show the final source code first.

| Step | New business requirement | Data model | File |
|---|---|---|---|
| 1 | Store several things | List of names | [Step 1](steps/01_first_shopping_list.py) |
| 2 | Accept any number of items | Grow a list within a loop | [Step 2](steps/02_growing_shopping_list.py) |
| 3 | Keep repeated purchases but count unique products | List plus set | [Step 3](steps/03_counting_quantities.py) |
| 4 | Each product has related fixed fields | List of product tuples | [Step 4](steps/04_product_tuples.py) |
| 5 | Look up a product by its unique code and price it | Dictionary of tuples; list of selected codes | [Step 5](steps/05_dictionary_catalogue.py) |
| 6 | Store one line per product; edit quantities | Quantity dictionary | [Step 6](steps/06_quantity_dictionary.py) |
| 7 | Check stock and find unavailable items | Stock dictionary; sets of categories and codes | [Step 7](steps/07_inventory_and_sets.py) |
| 8 | Checkout, deduct stock, save a historical receipt | List of immutable tuple snapshots | [Step 8](steps/08_checkout_and_history.py) |
| 9 | Recommend items from earlier baskets | List of basket tuples, set comparison, count dictionary | [Step 9](steps/09_learn_from_baskets.py) |
| 10 | Bring all functions into a working application | All four collections | [Final program](shopping_cart.py) |

## Detailed teaching notes

### 1. Why a list?
Anita: "Instead of creating milk, bread and butter as separate variables, can I keep them under one name?" Champuter shows a basket and writes `cart = ["Milk", "Bread", "Butter"]`.
Ask: What if the customer changes the number of items? Run the for loop and add a fourth item.

### 2. Grow the list
Start at `cart = []`. Ask the learner to predict the list after each input. Demo: Milk, Bread, Milk, done. The completed list is in the same order as input. Discuss append, len and why an index is not a value. The code uses while True and break; explain the stopping condition.

### 3. Units versus distinct products
Put three milk cartons and one bread and one butter on the table. The list length is 5; the set length is 3. Do not replace the list with a set: that would lose purchase quantities. Use list.count to count each product. Explain that repeated count calls scan the list repeatedly.

### 4. Make a product record
A packet has a code, name, price and category. Show a tuple as a fixed field sequence. Students first access products[0][2], then unpack code, name, price, category. A tuple of immutable fields makes a useful value record; a price change means replacing the product tuple in the catalogue.

### 5. Why a dictionary?
Suppose two items have the same display name but different pack sizes. Each SKU must be unique. We need a mapping from code to information, not a position in a list. Use a dictionary. Demonstrate: M01, B01, M01 gives 30 + 40 + 30 = 100. Explain that catalogue membership tests keys and missing keys must be handled.

### 6. Compress repeated items into quantities
Write each addition on the board and update the quantity dictionary. M01:1, B01:1, M01:2. Remove one milk and get total 70. Introduce get(code, 0) only after manually showing the if/else version. Zero quantity removes the key.

### 7. Sets and stock
Use real shelf cards: a zero-quantity product is unavailable, but a product with 2 units is also insufficient if 3 are requested. Sets answer existence and uniqueness; a stock dictionary answers quantity. Demonstrate the set difference, then a quantity check.

### 8. Checkout is a state transition
Before: stock M01=5, B01=3; cart M01=2, B01=1. Validate *all* lines first. Then generate an immutable receipt, decrement stock, append receipt, clear cart. After: stock M01=3, B01=2; cart empty. Ask what would happen if the second item were out of stock. Explain why the first item must not be decremented prematurely.

### 9. Learning from transactions
Three historical baskets contain both milk and bread. Two also contain butter; one also contains eggs.

```text
Milk + Bread + Butter
Milk + Bread + Butter
Milk + Bread + Eggs
```

Matching baskets = 3. Butter observed in 2/3, eggs in 1/3. Rank by count. This is a transparent empirical co-occurrence recommender, a simple data-driven AI technique. It is not a generative model; observed frequencies are not guaranteed probabilities of future behaviour. Count each item once per basket and exclude products already in the cart or out of stock. No matching examples? Say there is not enough evidence instead of inventing a recommendation. After checkout, append the basket and observe updated counts.

### 10. Final working demonstration
1. Show catalogue, including unavailable A01.
2. Add two M01 and one B01; view Rs 100.
3. Request recommendations: Butter 2/3, Eggs 1/3.
4. Add A01 and show the rejection; verify original cart intact.
5. Cancel checkout and confirm no stock changed.
6. Confirm checkout; show receipt, reduced stock, empty cart and history.
7. Explain that only simulated checkout occurs. Nothing is charged.

### Formal academic summary
- A **list** is an ordered mutable sequence allowing duplicate entries. Used for initial cart and chronological order history.
- A **tuple** is an immutable sequence. Used for fixed product records and immutable receipt snapshots.
- A **set** stores unique hashable elements with no guaranteed positional order. Used for distinct categories, available product codes and basket comparisons.
- A **dictionary** maps unique hashable keys to values. Used for catalogue, cart quantities, inventory and recommendation counts.
- Linear traversal costs O(n). A dictionary key lookup and set membership have typical average O(1) lookup; repeated list.count calls can become quadratic in the number of distinct elements.
- Checkout validates all lines before updating stock. Recommendation scans historical baskets, tests subset relationships, counts co-occurring products, and sorts candidates by frequency.
- Data-derived suggestions depend on data coverage and quality. Small synthetic datasets illustrate the mechanism only.

## Practice assignments
See [assignments](assignments.md) and [assessment](assessment.md). Run [automated tests](tests/test_shopping_cart.py). Do not show the solutions before the student attempts the next requirement.

## Scope and next extensions
Prices are fictional whole rupee prices. The data is synthetic; no actual Easy Mandi inventory or customer data is used. All state is in memory and lasts only for a session. A later Intermediate project can add JSON persistence, real decimal pricing, categories, discounts, concurrent inventory updates and a more robust recommender. A production commerce system would require transactional storage, authentication, payment integrations and applicable compliance.

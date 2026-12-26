# Intelligent Shopping Cart — Part 2: OOP
Pacing estimates, not measured playback duration.
| Start | Scene |
|---|---|
| 00:00 | Picture hook — two customers |
| 01:30 | What you will learn in this video |
| 02:30 | Revisit version one |
| 04:00 | The supermarket expands |
| 06:00 | Object = data plus behaviour |
| 08:00 | Class versus instance — write Product |
| 10:00 | Three product objects |
| 12:00 | Understanding self |
| 14:00 | Product methods and validation |
| 16:00 | Lists of objects |
| 18:00 | Dictionary of objects |
| 20:00 | ProductCatalogue class |
| 23:00 | CartItem — product and quantity |
| 25:00 | ShoppingCart and composition |
| 27:00 | Adding products — validate then update |
| 29:00 | Update and remove |
| 31:00 | The itemized bill |
| 33:00 | Execute Easy Mandi Mini V2 |
| 36:00 | Independent customers, shared products |
| 38:00 | Reusable data-driven recommendation |
| 41:00 | Tests — normal and exceptional cases |
| 43:00 | Predict before executing |
| 45:00 | Build your own version |
| 46:30 | Where is my cart saved? |
| 47:30 | Formal academic summary |

Planned total: 49.5 minutes.

## Picture hook — two customers / चित्र से शुरुआत — दो ग्राहक
Show thumbnail / two-shopper picture hook.
**anita (EN):** Champuter, our first cart worked for me. But Basanti is also shopping. Can she have a separate cart without affecting mine?
**anita (HI):** Champuter, हमारा पहले वाला cart मेरे लिए काम करता था। लेकिन Basanti भी shopping कर रही हैं। क्या उनके पास अलग cart हो सकता है, जिससे मेरे cart पर असर न पड़े?
**champuter (EN):** Imagine a supermarket with ten thousand products and a hundred customers. The catalogue belongs to the supermarket; baskets belong to individual shoppers. Today we will build version two, and discover why classes and objects are so useful. We will keep all the work from part one.
**champuter (HI):** दस हजार products और सौ customers वाला supermarket सोचो। Catalogue दुकान का है, लेकिन basket अलग-अलग customer की। आज version two बनाएंगे और समझेंगे classes और objects क्यों उपयोगी हैं। Part one का काम बेकार नहीं होगा।
On screen: One shop • two customers
```text
Shared catalogue → Milk, Bread, Butter, Eggs
Anita → two Milk, one Bread
Basanti → one Butter, one Eggs
```

## What you will learn in this video / इस वीडियो में आप क्या सीखेंगे
On screen: Learning objectives
```text
Classes and objects
Instance attributes, self and methods
Collections of Product objects
ProductCatalogue • CartItem • ShoppingCart
Independent carts and recommendations
Testing and formal summary
```
**champuter (EN):** At the end of this lesson you will run an object-oriented application. You will create four classes, see how objects collaborate, validate quantities and share a product catalogue. We do not need inheritance or polymorphism yet. We will develop those when there is a real requirement.
**champuter (HI):** इस lesson के अंत में आप object-oriented application चलाएंगे। चार classes बनाएंगे, objects का collaboration समझेंगे, quantities validate करेंगे और catalogue share करेंगे। अभी inheritance या polymorphism की जरूरत नहीं है। जब असली requirement आएगी तब सीखेंगे।

## Revisit version one / Version one दोबारा चलाएं
Execute actual program: 01_procedural_cart.py
```python
products = {"M01": ("Milk", 30), "B01": ("Bread", 40)}
cart = {"M01": 2, "B01": 1}
total = 0
for code, quantity in cart.items():
    name, price = products[code]
    total += price * quantity
print("Total:", total)

```
```text
Total: 100

```
**champuter (EN):** Our previous cart is a dictionary of quantities and the catalogue a dictionary of tuples. We traverse each code, multiply price by quantity, and accumulate the total. Two packets of milk and one bread cost one hundred rupees. It works. We are going to refactor, not discard, this logic.
**champuter (HI):** पिछले cart में dictionary में quantities और catalogue में tuples थे। हर code पर price और quantity multiply करके total में जोड़ते हैं। दो milk और एक bread का bill सौ रुपये है। Logic सही है। इसे फेंकेंगे नहीं, refactor करेंगे।

## The supermarket expands / Supermarket की requirements बढ़ती हैं
On screen: Product requirements
```text
Code • Name • Price
Later: manufacturer, category, stock, discount, expiry
What happens when the data and operations grow?
```
**anita (EN):** I want stock, manufacturer and category as well as the price. Can we keep adding positions to each tuple?
**anita (HI):** मुझे price के साथ stock, manufacturer और category भी चाहिए। क्या tuple में positions बढ़ाते रहें?
**champuter (EN):** We could, or we could use a named-field dictionary. But we also need operations associated with the product, such as displaying its details and eventually calculating a discount. A class is a natural way to organize related data and behaviour. In this episode we keep just the first three fields so that the design is easy to follow.
**champuter (HI):** कर सकते हैं, या named fields वाली dictionary इस्तेमाल कर सकते हैं। लेकिन product के साथ operations भी जोड़ने हैं, जैसे details दिखाना और बाद में discount calculate करना। Class data और behaviour को साथ organize करती है। इस episode में केवल पहले तीन fields रखेंगे।

## Object = data plus behaviour / Object अर्थात data और behaviour
On screen: A product object
```text
Milk
code: M01
name: Milk
price: 30
Behaviour: details()
```
**champuter (EN):** A milk carton in a shop is a physical object. In a program, a product object is a representation of selected information about that product. Attributes hold its state. Methods provide related behaviour. We choose the fields relevant to the problem; milk does not need every property of a real carton.
**champuter (HI):** दुकान में milk का packet एक physical object है। Program में product object उस product की जरूरी information का representation है। Attributes state रखते हैं। Methods behaviour देते हैं। समस्या के हिसाब से fields चुनते हैं, असली packet की हर detail नहीं चाहिए।
**anita (EN):** So a product can remember its price and explain its own details?
**anita (HI):** तो product अपनी price याद रख सकता है और अपनी details भी बता सकता है?

## Class versus instance — write Product / Class और instance — Product लिखें
On screen: One definition, many instances
```text
Product class
   ↳ Milk: M01, 30
   ↳ Bread: B01, 40
   ↳ Butter: T01, 55
```
Execute actual program: 02_product.py
```python
class Product:
    def __init__(self, code, name, price):
        self.code = code
        self.name = name
        self.price = price

milk = Product("M01", "Milk", 30)
bread = Product("B01", "Bread", 40)
print(milk.name)
print(bread.price)

```
```text
Milk
40

```
**champuter (EN):** The class defines the structure and behaviour. Calling Product creates a new instance; Python invokes double underscore init to initialize it. Code, name and price are parameters. We assign them to attributes of the instance. The two calls produce two different objects.
**champuter (HI):** Class structure और behaviour define करती है। Product को call करने पर नया instance बनता है; Python double underscore init को initialize करने के लिए चलाता है। Code, name और price parameters हैं। इन्हें instance attributes में assign करते हैं। दोनों calls से अलग objects बनते हैं।

## Three product objects / तीन Product objects
Execute actual program: 03_product_methods.py
```python
milk = Product("M01", "Milk", 30)
bread = Product("B01", "Bread", 40)
print(milk.details())
print(bread.details())
```
```text
M01 Milk Rs 30
B01 Bread Rs 40

```
**champuter (EN):** Milk has its own code and price, bread has its own. Each object has independent state even though all share the same class definition. The name milk is a reference to an object, not the class itself.
**champuter (HI):** Milk का अपना code और price है, bread का अपना। दोनों एक class definition share करते हैं लेकिन state अलग है। milk नाम object का reference है, class नहीं।

## Understanding self / self को समझें
On screen: Method call
```text
milk.details() → self refers to milk
bread.details() → self refers to bread
Each method accesses the current instance
```
**champuter (EN):** Self is the conventional name for the first parameter of an instance method. When we call milk dot details, Python supplies milk as that parameter. When we call bread dot details, Python supplies bread. The method can therefore use self dot name and self dot price. Self is not a reserved keyword.
**champuter (HI):** Self instance method के पहले parameter का conventional नाम है। milk dot details call करें, Python milk को parameter में देता है। bread dot details में bread देता है। इसलिए method self dot name और self dot price access करती है। Self reserved keyword नहीं है।
**anita (EN):** If I change bread price, milk price stays the same?
**anita (HI):** अगर bread की price बदलूं, milk की price वही रहेगी?
**champuter (EN):** Yes, these are separate instances. We will keep catalogue prices unchanged for this episode. Later we will distinguish current prices from a completed order’s historical prices.
**champuter (HI):** हां, instances अलग हैं। इस episode में catalogue की prices नहीं बदलेंगे। बाद में current price और पुराने order की price अलग रखेंगे।

## Product methods and validation / Product methods और validation
Execute actual program: 03_product_methods.py
```python
class Product:
    def __init__(self, code, name, price):
        if not isinstance(code, str) or not code or not isinstance(name, str) or not name:
            raise ValueError("Code and name are required")
        if type(price) is not int or price < 0:
            raise ValueError("Price must be a nonnegative whole rupee amount")
        self.code = code
        self.name = name
        self.price = price

    def details(self):
        return f"{self.code} {self.name} Rs {self.price}"
```
```text
M01 Milk Rs 30
B01 Bread Rs 40

```
**champuter (EN):** Details is an instance method. It returns a string rather than printing directly. This makes it reusable in a terminal, a web application, or a test. The constructor now rejects a negative or non-integer price. We use whole rupees for this beginner project.
**champuter (HI):** Details instance method है। यह सीधे print नहीं करती, string return करती है। इसलिए terminal, web application और test में reuse कर सकते हैं। Constructor negative या non-integer price reject करता है। Beginner project में whole rupees इस्तेमाल करेंगे।

## Lists of objects / Objects की list
Execute actual program: 04_collections_of_objects.py
```python
products = [Product("M01", "Milk", 30), Product("B01", "Bread", 40), Product("T01", "Butter", 55)]
for product in products:
    print(product.details())
```
```text
M01 Milk Rs 30
B01 Bread Rs 40
T01 Butter Rs 55
Found: Bread

```
**champuter (EN):** An object can be an element of a list just as a string or tuple can be. Looping over products gives one Product object at a time. We can ask each object for its details. Traversal still costs linear time.
**champuter (HI):** Object भी string या tuple की तरह list का element हो सकता है। Loop में एक-एक Product object मिलता है। हर object से details पूछ सकते हैं। Traversal अभी भी linear time है।

## Dictionary of objects / Objects की dictionary
Execute actual program: 04_collections_of_objects.py
```python
by_code = {}
for product in products:
    by_code[product.code] = product
print("Found:", by_code["B01"].name)
```
```text
M01 Milk Rs 30
B01 Bread Rs 40
T01 Butter Rs 55
Found: Bread

```
**champuter (EN):** A dictionary maps a unique product code to a Product object. The old tuple required an index. Now we retrieve the object and read its named attribute. The average-case lookup remains constant time. Collections and classes complement each other.
**champuter (HI):** Dictionary unique product code को Product object से map करती है। पुराने tuple में index चाहिए था। अब object retrieve करके named attribute पढ़ते हैं। Average lookup constant time ही है। Collections और classes एक दूसरे के पूरक हैं।

## ProductCatalogue class / ProductCatalogue class
Execute actual program: 05_catalogue.py
```python
class ProductCatalogue:
    def __init__(self):
        self.products = {}

    def add_product(self, product):
        if product.code in self.products:
            return False
        self.products[product.code] = product
        return True

    def find(self, code):
        return self.products.get(code)

    def display(self):
        for product in self.products.values():
            print(product.details())
```
```text
M01 Milk Rs 30
B01 Bread Rs 40
T01 Butter Rs 55
E01 Eggs Rs 60
Lookup: B01 Bread Rs 40
Missing: None
Duplicate accepted: False

```
**champuter (EN):** Who manages the catalogue? Product represents one product. ProductCatalogue manages a dictionary of products. Add product rejects duplicate codes rather than silently replacing records. Find returns an object or None and display asks every product for its details. Initialize the dictionary inside init so each catalogue gets its own data.
**champuter (HI):** Catalogue कौन manage करेगा? Product एक product को represent करता है। ProductCatalogue products की dictionary manage करता है। Add product duplicate code reject करता है। Find object या None लौटाता है और display हर product की details पूछता है। dictionary init में बनाएं ताकि हर catalogue का अपना data हो।
**anita (EN):** So one catalogue can contain many products. We have one object using other objects.
**anita (HI):** तो एक catalogue में कई products होंगे। एक object दूसरे objects इस्तेमाल कर रहा है।

## CartItem — product and quantity / CartItem — product और quantity
On screen: Product versus CartItem
```text
Product: M01 Milk, Rs 30
CartItem: references Milk, quantity 2
Line amount = 30 × 2 = 60
```
Execute actual program: 06_cart_item.py
```python
class CartItem:
    def __init__(self, product, quantity):
        if type(quantity) is not int or quantity <= 0:
            raise ValueError("Quantity must be a positive integer")
        self.product = product
        self.quantity = quantity

    def amount(self):
        return self.product.price * self.quantity

milk = Product("M01", "Milk", 30)
item = CartItem(milk, 2)
print(item.amount())
```
```text
60

```
**champuter (EN):** A product is not a purchase. Two customers may buy the same product in different quantities. CartItem holds a Product reference and a positive integer quantity. Its amount method multiplies price and quantity. No separate copy of the product name or price is necessary in this version.
**champuter (HI):** Product और purchase अलग हैं। दो customers एक product अलग-अलग quantity में खरीद सकते हैं। CartItem Product reference और positive integer quantity रखता है। Amount method price को quantity से multiply करती है। इस version में product name या price की अलग copy जरूरी नहीं है।

## ShoppingCart and composition / ShoppingCart और composition
On screen: Our four-class architecture
```text
ProductCatalogue → dictionary of Product objects
ShoppingCart → uses catalogue
ShoppingCart.items → code : CartItem
CartItem → references one Product + quantity
```
**champuter (EN):** ShoppingCart receives a catalogue and creates an empty dictionary of CartItem objects. Each cart owns its own items dictionary; the catalogue can be shared by many carts. Composition lets objects collaborate. Here the arrow from a cart to a catalogue is a reference, not inheritance.
**champuter (HI):** ShoppingCart catalogue लेता है और CartItem objects की empty dictionary बनाता है। हर cart की अपनी items dictionary है, catalogue कई carts share कर सकते हैं। Composition से objects सहयोग करते हैं। Cart से catalogue का arrow reference है, inheritance नहीं।
On screen: Constructor
```text
class ShoppingCart:
    def __init__(self, catalogue):
        self.catalogue = catalogue
        self.items = {}
```

## Adding products — validate then update / Product जोड़ें — validate फिर update
On screen: Add-item logic
```text
Find product by code
Reject unknown code or invalid quantity
Existing key → increase quantity
New key → create CartItem
Return True / False
```
Execute actual program: 07_cart_methods.py
```python
def add_item(self, code, quantity=1):
        product = self.catalogue.find(code)
        if product is None or type(quantity) is not int or quantity <= 0:
            return False
        if code in self.items:
            self.items[code].quantity += quantity
        else:
            self.items[code] = CartItem(product, quantity)
        return True
```
```text
Product | Qty | Price | Amount
Milk | 2 | 30 | 60
Bread | 1 | 40 | 40
Total: Rs 100
Unknown accepted: False
Negative accepted: False
Product | Qty | Price | Amount
Milk | 2 | 30 | 60
Total: Rs 60

```
**champuter (EN):** We reuse the dictionary idea from part one. If the code is present, update the quantity of its CartItem. Otherwise create a new CartItem. Validate before changing any state. A return value tells the interface whether the operation succeeded.
**champuter (HI):** Part one वाली dictionary technique reuse करते हैं। Code मौजूद है तो CartItem की quantity बढ़ाएं। नहीं है तो नया CartItem बनाएं। State बदलने के पहले validation करें। Return value interface को सफलता या failure बताती है।

## Update and remove / Quantity बदलें और हटाएं
On screen: Business rules
```text
Positive integer → valid quantity
Zero in set_quantity → removes product
Negative or unknown code → unchanged cart
No inventory check until Part 3
```
Execute actual program: 07_cart_methods.py
```python
def set_quantity(self, code, quantity):
        if self.catalogue.find(code) is None or type(quantity) is not int or quantity < 0:
            return False
        if quantity == 0:
            self.items.pop(code, None)
        else:
            self.items[code] = CartItem(self.catalogue.find(code), quantity)
        return True
```
```text
Product | Qty | Price | Amount
Milk | 2 | 30 | 60
Bread | 1 | 40 | 40
Total: Rs 100
Unknown accepted: False
Negative accepted: False
Product | Qty | Price | Amount
Milk | 2 | 30 | 60
Total: Rs 60

```
**champuter (EN):** Zero is permitted for set quantity and means remove the entry. Zero is not accepted for add. If the code is unknown or the quantity negative, we return false without changing the cart. These rules are easier to maintain when they live inside the class.
**champuter (HI):** Set quantity में zero का मतलब entry हटाना है। Add में zero accept नहीं होगा। Unknown code या negative quantity पर cart बिना बदलाव false लौटाता है। Rules class में रखना maintenance आसान करता है।

## The itemized bill / Itemized bill
On screen: Collaborating objects
```text
ShoppingCart.total()
  → CartItem.amount()
      → Product.price × quantity
60 + 40 = 100
```
Execute actual program: 07_cart_methods.py
```python
def total(self):
    amount = 0
    for item in self.items.values():
        amount += item.amount()
    return amount
```
```text
Product | Qty | Price | Amount
Milk | 2 | 30 | 60
Bread | 1 | 40 | 40
Total: Rs 100
Unknown accepted: False
Negative accepted: False
Product | Qty | Price | Amount
Milk | 2 | 30 | 60
Total: Rs 60

```
**champuter (EN):** The cart is responsible for totaling the amounts; each item knows its own amount. This allows methods to have focused responsibilities. Show bill traverses items and displays the name, quantity, price and amount. With k distinct items, calculating a bill takes linear time in k.
**champuter (HI):** Cart amounts जोड़ने का जिम्मेदार है; हर item अपना amount जानता है। Methods का काम focused रहता है। Show bill items traverse करके name, quantity, price और amount दिखाती है। k distinct items पर bill का time linear है।

## Execute Easy Mandi Mini V2 / Easy Mandi Mini V2 चलाएं
On screen: Menu-driven application
```text
A Add | Q Set quantity | B Bill
S Switch customer | R Recommend
L Catalogue | X Exit
```
Execute actual program: 10_oop_cart.py
```python
catalogue = make_catalogue()
carts = {"Anita": ShoppingCart(catalogue), "Basanti": ShoppingCart(catalogue)}
# main() coordinates the menu; object methods handle logic.
```
```text
Easy Mandi Mini V2
M01 Milk Rs 30
B01 Bread Rs 40
T01 Butter Rs 55
E01 Eggs Rs 60
Customer: Anita
A Add | Q Set quantity | B Bill | S Switch | R Recommend | L Catalogue | X Exit
Product code:
Quantity:
Updated.
Customer: Anita
A Add | Q Set quantity | B Bill | S Switch | R Recommend | L Catalogue | X Exit
Product code:
Quantity:
Updated.
Customer: Anita
A Add | Q Set quantity | B Bill | S Switch | R Recommend | L Catalogue | X Exit
Product | Qty | Price | Amount
Milk | 2 | 30 | 60
Bread | 1 | 40 | 40
Total: Rs 100
Customer: Anita
A Add | Q Set quantity | B Bill | S Switch | R Recommend | L Catalogue | X Exit
Butter 2 of 3 matching baskets
Eggs 1 of 3 matching baskets
Customer: Anita
A Add | Q Set quantity | B Bill | S Switch | R Recommend | L Catalogue | X Exit
Customer: Basanti
A Add | Q Set quantity | B Bill | S Switch | R Recommend | L Catalogue | X Exit
Product code:
Quantity:
Updated.
Customer: Basanti
A Add | Q Set quantity | B Bill | S Switch | R Recommend | L Catalogue | X Exit
Product code:
Quantity:
Updated.
Customer: Basanti
A Add | Q Set quantity | B Bill | S Switch | R Recommend | L Catalogue | X Exit
Product | Qty | Price | Amount
Butter | 1 | 55 | 55
Eggs | 1 | 60 | 60
Total: Rs 115
Customer: Basanti
A Add | Q Set quantity | B Bill | S Switch | R Recommend | L Catalogue | X Exit
Customer: Anita
A Add | Q Set quantity | B Bill | S Switch | R Recommend | L Catalogue | X Exit
Product | Qty | Price | Amount
Milk | 2 | 30 | 60
Bread | 1 | 40 | 40
Total: Rs 100
Customer: Anita
A Add | Q Set quantity | B Bill | S Switch | R Recommend | L Catalogue | X Exit
Product code:
Quantity:
Invalid code or quantity.
Customer: Anita
A Add | Q Set quantity | B Bill | S Switch | R Recommend | L Catalogue | X Exit
Product code:
Quantity:
Updated.
Customer: Anita
A Add | Q Set quantity | B Bill | S Switch | R Recommend | L Catalogue | X Exit
Product | Qty | Price | Amount
Milk | 2 | 30 | 60
Total: Rs 60
Customer: Anita
A Add | Q Set quantity | B Bill | S Switch | R Recommend | L Catalogue | X Exit
Bye. Carts were not saved.

```
**champuter (EN):** This is the complete application, not a screenshot of simulated results. Anita adds two milk and one bread; the total is one hundred. Switch to Basanti and add butter and eggs for one hundred fifteen. Switch back and Anita’s bill remains one hundred. Try a negative quantity and remove bread. The cart refuses invalid changes and updates valid ones.
**champuter (HI):** यह पूरा application है, simulated output का screenshot नहीं। Anita दो milk और एक bread जोड़ती है; total सौ। Basanti में switch करके butter और eggs जोड़ें, एक सौ पंद्रह। वापस Anita का bill सौ ही है। Negative quantity try करें और bread हटाएं। Invalid change reject होगा, valid update होगा।

## Independent customers, shared products / Independent customers, shared products
Execute actual program: 08_multiple_customers.py
```python
anita_cart = ShoppingCart(catalogue)
basanti_cart = ShoppingCart(catalogue)
# Each cart owns its own items.
```
```text
Anita: 100
Basanti: 115
Anita after removal: 40
Basanti unchanged: 115

```
**champuter (EN):** Both carts refer to the same catalogue, but the quantities belong to distinct CartItem objects. Removing a product from Anita’s cart cannot remove it from Basanti’s cart. We create instance dictionaries inside init, not as shared class attributes. This is a central object-oriented design lesson.
**champuter (HI):** दोनों carts एक catalogue को refer करते हैं, लेकिन quantities अलग CartItem objects की हैं। Anita से product हटाने पर Basanti से नहीं हटेगा। Instance dictionary init में बनाते हैं, shared class attribute नहीं। यह OOP का महत्वपूर्ण design lesson है।

## Reusable data-driven recommendation / Reusable data-driven recommendation
On screen: Fictional past baskets
```text
1: Milk Bread Butter
2: Milk Bread Butter
3: Milk Bread Eggs
4: Bread Butter
Current: Milk Bread
```
Execute actual program: 09_recommendations.py
```python
def recommend(cart, past_baskets):
    """Return matching-basket count and co-purchase counts; use synthetic examples."""
    if not cart.items:
        return 0, {}
    counts = {}
    matched = 0
    for basket in past_baskets:
        if all(code in basket for code in cart.items):
            matched += 1
            # Count each candidate only once per basket.
            for code in dict.fromkeys(basket):
                if code not in cart.items and cart.catalogue.find(code) is not None:
                    counts[code] = counts.get(code, 0) + 1
    # Descending evidence, product code breaks ties deterministically.
    return matched, dict(sorted(counts.items(), key=lambda pair: (-pair[1], pair[0])))
```
```text
Butter 2 of 3
Eggs 1 of 3

```
**champuter (EN):** Earlier we counted only baskets containing milk and bread. Now the same function reads whatever codes are in the current cart. It checks all selected codes, counts other known products once per matching basket, and orders suggestions by count. For milk and bread, butter has two of three matches and eggs one of three. No result means no recommendation.
**champuter (HI):** पहले केवल milk और bread वाले baskets गिने थे। अब function current cart के सारे codes पढ़ता है। सभी selected codes check करता है, हर matching basket में बाकी known products एक बार count करता है और count से suggestions order करता है। Milk और bread पर butter के तीन में दो, eggs के तीन में एक match हैं। Result नहीं तो recommendation नहीं।
**anita (EN):** Is it learning what might go with my basket?
**anita (HI):** क्या यह मेरे basket के साथ क्या जा सकता है, सीख रहा है?
**champuter (EN):** It derives a pattern from invented data. This is a co-purchase frequency baseline, not a trained machine-learning model or a promise of what someone will buy. Later we will use persistent order history.
**champuter (HI):** यह invented data से pattern निकालता है। यह co-purchase frequency baseline है, trained machine-learning model या किसी की खरीदारी की guarantee नहीं। बाद में saved order history इस्तेमाल करेंगे।

## Tests — normal and exceptional cases / Tests — normal और exceptional cases
On screen: Automated checks
```text
Duplicate product rejected
Unknown code and negative quantity rejected
Empty cart = 0
Two milk + bread = 100
Independent carts
Recommendation counts, duplicate candidate once
```
Execute actual program: 11_self_test.py
```python
assert a.total() == 100
assert not a.add_item("X99")
assert b.total() == 150
# All assertions run in the complete scenario test.
```
```text
All scenario assertions passed.

```
**champuter (EN):** Our tests verify eleven behaviours, including separate carts, invalid updates and recommendations. They run with Python unittest. A test checks the result automatically, without a person reading every line of output. The supplied test file imports the full application without starting the menu.
**champuter (HI):** Tests ग्यारह behaviours को verify करते हैं, independent carts, invalid updates और recommendations समेत। Python unittest से run करें। Test अपने आप result check करता है। Test file पूरे application को import करती है, menu शुरू नहीं होता।
On screen: Command
```text
python -m unittest discover -s tests -v
```

## Predict before executing / Execute करने से पहले predict करें
On screen: Code → output
```text
milk = Product("M01", "Milk", 30)
item1 = CartItem(milk, 2)
item2 = CartItem(milk, 5)
print(item1.amount(), item2.amount())
```
Pause 8 seconds for student prediction.
**champuter (EN):** The answer is sixty and one hundred fifty. Same Product reference, different quantities. For output to code, decide whether calling item amount or printing item quantity gives the line amount. Try ten questions in each test on the student portal.
**champuter (HI):** सही answer sixty और one hundred fifty है। Product reference एक, quantities अलग। Output to code में सोचो line amount के लिए item amount call करेंगे या item quantity print करेंगे। Student portal में दोनों tests के दस-दस questions हल करो।
On screen: Output → code
```text
Expected: 60
item = CartItem(milk, 2)
A. print(item.quantity)
B. print(item.product.price)
C. print(item.amount())
```
Pause 6 seconds for student prediction.
**champuter (EN):** Correct answer C. It calls the method that computes the line amount.
**champuter (HI):** सही answer C है। यह line amount calculate करने वाला method call करता है।

## Build your own version / अपना version बनाएं
On screen: Six programming assignments
```text
A1 Product objects
A2 Catalogue lookup
A3 CartItem amount
A4 Independent carts
A5 Discount method
A6 Co-purchase counts
```
**champuter (EN):** Attempt the programming assignments independently. Test sample inputs and edge cases. The student portal has reference solutions and bilingual assessments. Report your scores, completed assignments and doubts using the WhatsApp report form. The next episode will build directly on your version two.
**champuter (HI):** Programming assignments खुद attempt करें। Sample inputs और edge cases test करें। Student portal पर reference solutions और bilingual assessments हैं। WhatsApp report form से scores, completed assignments और doubts भेजें। अगला episode इसी version two पर बनेगा।

## Where is my cart saved? / Cart कहां save हुआ?
On screen: RAM vs persistent storage
```text
ProductCatalogue, ShoppingCart and CartItem objects
  → RAM while program runs
Exit → unsaved carts disappear
Part 3: serialize to JSON, load and restore; inventory and sets
```
**anita (EN):** I reopened the application, and my previous cart is gone!
**anita (HI):** मैंने application फिर खोला, और मेरा पुराना cart गायब!
**champuter (EN):** We have organized data into objects but it still lives in memory. Next we will convert object state to JSON-friendly data, write it to a file, and rebuild objects when the program starts. We will also check inventory.
**champuter (HI):** हमने data objects में organize किया, लेकिन अभी memory में है। अगले भाग में object state को JSON-friendly data में बदलेंगे, file में लिखेंगे, और program शुरू होते ही objects rebuild करेंगे। Inventory भी check करेंगे।

## Formal academic summary / औपचारिक अकादमिक सारांश
On screen: Object-oriented programming
```text
Class: defines a type and behaviour
Object: instance of a class
Attribute: state associated with instance
Method: behaviour associated with class
self: current instance
__init__: initializes an instance
```
**champuter (EN):** Formally a class defines the attributes and behaviour of its instances. Instance methods receive a reference to their current object. Encapsulation organizes data and related operations within a useful interface; composition builds objects using other objects. Python does not enforce private attributes in this simple design.
**champuter (HI):** औपचारिक रूप से class अपने instances के attributes और behaviour define करती है। Instance methods current object का reference लेती हैं। Encapsulation data और operations को interface में organize करती है; composition दूसरे objects से objects बनाती है। इस simple design में Python private attributes enforce नहीं करती।
On screen: Our design and efficiency
```text
Product: code, name, price, details()
Catalogue: product lookup average O(1)
CartItem: product reference, quantity, amount()
ShoppingCart: independent items dictionary
Bill time O(k) for k distinct product codes
V2: RAM only • Part 3: persistent storage
```
**champuter (EN):** We did not throw away collections. We organized them into collaborating objects. A product catalogue still uses a dictionary, an itemized bill still uses a loop and our recommendation still counts patterns. You have successfully transformed a procedural application into an object-oriented application. Namaskar and happy programming.
**champuter (HI):** Collections को हमने छोड़ा नहीं। हमने collaborating objects में organize किया। Catalogue dictionary इस्तेमाल करता है, bill loop इस्तेमाल करता है और recommendation patterns count करती है। आपने procedural application को object-oriented application में बदल दिया। Namaskar और happy programming।

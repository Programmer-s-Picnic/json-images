# Part 1 — detailed screenplay
Estimated chapter allotments; playback length depends on speech engine, Python tracing and viewer pauses.
| Time | Scene |
|---|---|
| 00:00 | Picture hook — a shopping basket |
| 01:12 | What you will learn in this video |
| 02:12 | Why individual variables fail |
| 03:36 | A basket becomes a list |
| 05:06 | Dry run — growing list |
| 06:18 | Insert, remove and pop |
| 07:48 | Interactive cart — arbitrary input |
| 10:12 | List references and copying |
| 11:30 | A product needs more than a name |
| 12:42 | Tuples and unpacking |
| 14:12 | Product catalogue — list of tuples |
| 15:47 | Dictionary — keys and values |
| 17:24 | Dictionary operations |
| 18:35 | First bill — list of product codes |
| 20:24 | Why count quantities instead of repeating codes? |
| 21:35 | Counting quantities — first if, then get |
| 23:24 | Remove and change quantities |
| 24:54 | An itemized bill |
| 26:42 | Organise the cart into functions |
| 29:00 | Execute the complete basic cart |
| 31:48 | AI preview — learn a pattern from baskets |
| 33:54 | Test the program yourself |
| 35:06 | Predict before executing |
| 36:30 | Build a better version |
| 37:36 | Why our next step is a Product class |
| 38:36 | Formal academic summary |

Planned teaching allotment: 40.6 minutes. This is a pacing plan, not a measured render.

## Picture hook — a shopping basket / चित्र से शुरुआत — shopping basket
Visual: supermarket picture hook
**Anita (EN):** I am buying milk and bread. Champuter, you have added another carton of milk! How many items do we have now?
**Anita (HI):** मैं milk और bread खरीद रही हूँ। Champuter, आपने एक और milk packet डाल दिया! अब हमारे पास कितने items हैं?
- Visual action: wait — 
**Champuter (EN):** Three units, but only two different products. Now imagine a supermarket with thousands of products and thousands of customers. A computer must represent every basket, find the price of each product and calculate the bill. We will develop that program ourselves, not just memorize Python syntax.
**Champuter (HI):** तीन units हैं, लेकिन अलग-अलग products सिर्फ दो हैं। अब एक बड़े supermarket की कल्पना करो। Computer को हर basket, हर product की price और bill संभालना होगा। हम खुद यह program बनाएंगे, सिर्फ Python syntax याद नहीं करेंगे।
On screen: Our challenge

```text
3 units • 2 distinct products
MILK + BREAD + MILK
How will a program remember this basket?
```

## What you will learn in this video / इस वीडियो में आप क्या सीखेंगे
On screen: What you will learn

```text
Lists: variable-size baskets
Tuples: fixed product records
Dictionaries: code, price and quantity
Itemized bill and a working menu
A first data-driven suggestion
Next: convert to OOP
```
**Champuter (EN):** Welcome to part one of Learn With Champak's intelligent shopping application. We will build a small but useful terminal application. No classes yet. Every new data structure will solve a problem we actually encounter. By the end, you will be able to add, remove and change quantities, produce an itemized bill, and explain why product codes and quantities are stored in dictionaries.
**Champuter (HI):** Learn With Champak के intelligent shopping application के पहले भाग में आपका स्वागत है। आज हम terminal पर छोटा लेकिन उपयोगी application बनाएंगे। अभी class नहीं आएगी। हर data structure एक असली problem को solve करेगा। अंत में आप सामान जोड़ सकेंगे, quantity बदल सकेंगे, bill बना सकेंगे और समझेंगे कि dictionary क्यों जरूरी है।
On screen: Target: shopping cart V1

```text
Milk   2 × 30 = 60
Bread  1 × 40 = 40
TOTAL: Rs 100
Add • Change quantity • Bill • Exit
```

## Why individual variables fail / अलग-अलग variables क्यों काफी नहीं
Execute: 01_variables (actual Python)
**Anita (EN):** This solves our three-item example. What if I buy twenty items, or decide the number while I shop?
**Anita (HI):** तीन items के लिए यह ठीक है। लेकिन अगर बीस items खरीदूं, या shopping के दौरान संख्या तय हो तो?
**Champuter (EN):** We cannot know the number of purchases when writing the program. Creating a separate variable for each item makes adding, removing and traversing unnecessarily difficult. We want one variable that refers to a growing collection, and we want to use the same loop for three items or three hundred.
**Champuter (HI):** Program लिखते समय purchases की संख्या तय नहीं है। हर item का अलग variable बनाने से जोड़ना, हटाना और traversal मुश्किल हो जाता है। हमें एक ऐसी collection चाहिए जो बढ़ सके, और एक ही loop तीन items या तीन सौ items के लिए काम करे।
On screen: One variable — many values

```text
item1, item2, item3, ... ?
↓
cart = ["Milk", "Bread", "Milk"]
```

## A basket becomes a list / Basket बनेगी Python list
On screen: List

```text
cart = ["Milk", "Bread"]
cart.append("Milk")
Index:  0        1        2
       Milk     Bread    Milk
```
**Champuter (EN):** A list is an ordered, mutable collection. Square brackets contain the elements separated by commas. Mutable means we may change it after creation. Duplicates are allowed: two milk packets are two entries, and that is exactly what we want. The index of the first element is zero, the second is one. Negative index minus one selects the last element.
**Champuter (HI):** List एक ordered, mutable collection है। Square brackets के अंदर comma से अलग elements लिखते हैं। Mutable का मतलब है बनने के बाद बदल सकती है। Duplicate values allowed हैं; दो milk packets दो entries हैं। पहला index zero है, दूसरा one है। Minus one आखिरी element है।
**Anita (EN):** If I append another milk, will Python replace the earlier milk?
**Anita (HI):** अगर मैं दूसरा milk append करूं तो पहला milk replace होगा?
**Champuter (EN):** No. Append extends the list at the end. Predict the output before we run it.
**Champuter (HI):** नहीं। Append आखिरी जगह पर नया element जोड़ता है। Run करने से पहले output सोचो।
Execute: 02_list (actual Python)

## Dry run — growing list / Dry run — बढ़ती list
- Visual action: algorithmStep — Initial basket
- Visual action: algorithmStep — After append
**Champuter (EN):** The physical basket keeps the same three products as our list. Length counts positions, not distinct product types. Count scans the list and tells us how often a particular value occurs. Here there are three units and two milk packets. Notice that we did not manually create item number three.
**Champuter (HI):** Physical basket और list में वही तीन products हैं। Length positions गिनता है, distinct products नहीं। Count list में value कितनी बार आई, यह बताता है। यहाँ तीन units और दो milk packets हैं। हमने अलग से item number three variable नहीं बनाया।

## Insert, remove and pop / Insert, remove और pop
On screen: Changing the basket

```text
append(x) → at the end
insert(i,x) → before index i
remove(x) → first matching value
pop() → removes and returns last value
pop(i) → at index i
```
**Champuter (EN):** Now Anita changes her mind. Insert puts butter before the item at index one. Remove milk finds the first matching milk, not all milk packets. Pop removes and returns an item; with no argument it removes the last element. Removing a missing value raises ValueError. Popping an empty list raises IndexError. In a real application we check before removing.
**Champuter (HI):** अब Anita अपना निर्णय बदलती है। Insert butter को index one वाले item से पहले रखता है। Remove milk पहला matching milk हटाता है, सारे milk नहीं। Pop हटाए गए item को return भी करता है। Argument न हो तो आखिरी item हटेगा। Missing value remove करने पर ValueError, empty list pop करने पर IndexError आता है। Application में पहले check करेंगे।
Execute: 03_list_operations (actual Python)
**Anita (EN):** Why do positions shift after a removal?
**Anita (HI):** Remove के बाद index क्यों बदल जाते हैं?
**Champuter (EN):** Because the list remains a consecutive sequence. The old second position becomes the first after the first element is removed. So an index is a position, not a permanent product identity.
**Champuter (HI):** List एक लगातार sequence है। पहला element हटे तो पुरानी दूसरी position पहली बन जाती है। इसलिए index position है, permanent product identity नहीं।

## Interactive cart — arbitrary input / Keyboard से interactive cart
On screen: A loop that stops

```text
Create empty list
Read item
If done → stop
If not blank → append
Repeat
Display list
```
**Champuter (EN):** Let us turn a list into an actual interactive program. Begin with an empty list. In a while true loop, read a line, strip spaces, and compare the lower-case text with the stop word done. Break exits the loop before adding the stop word. Ignore empty input. We use enumerate with a starting value of one only for the printed serial number; the actual list index starts at zero.
**Champuter (HI):** अब list से असली interactive program बनाते हैं। Empty list से शुरू करें। While true loop में input पढ़ें, strip से spaces हटाएं और lower case में done से compare करें। Break loop को बंद करता है, done को cart में नहीं जोड़ता। Empty input ignore करें। Enumerate में one सिर्फ printed serial number के लिए है; असली index zero से है।
Execute: 04_keyboard_cart (actual Python)
On screen: Try three inputs

```text
Milk
Bread
Milk
done

1 Milk
2 Bread
3 Milk
Units: 3
```
- Visual action: wait — 
**Anita (EN):** If I enter done immediately, do we need a different program?
**Anita (HI):** अगर तुरंत done लिखूं तो अलग program चाहिए?
**Champuter (EN):** No. The loop exits and displays zero units. This is why a collection plus a loop solves a variable-sized problem. Pause here and type the program yourself. Try five items and an empty cart.
**Champuter (HI):** नहीं। Loop समाप्त होगा और zero units दिखेंगी। यही collection और loop की ताकत है। Pause करके code खुद लिखो। पांच items और empty cart दोनों test करो।

## List references and copying / List references और copy
Execute: aliasing (actual Python)
**Champuter (EN):** Assignment to another name does not copy a list. Both names refer to the same object. Changing other changes the list visible through cart. Copy creates a separate outer list. With strings this is sufficient; with nested mutable collections a shallow copy shares inner objects. Remember this when we save and restore shopping baskets later.
**Champuter (HI):** दूसरे variable को assign करने से list copy नहीं होती। दोनों names एक ही object को refer करते हैं। Other बदलने से cart में भी बदलाव दिखता है। Copy अलग outer list बनाती है। Strings में यह पर्याप्त है; nested mutable collections में shallow copy अंदर के objects share करती है। बाद में cart save करते समय यह याद रखना।
On screen: List recap

```text
Ordered • mutable • duplicates allowed
Index access: O(1)
Membership/count: O(n)
append: amortized O(1)
Middle insertion/removal: O(n)
```

## A product needs more than a name / Product का सिर्फ नाम काफी नहीं
On screen: Product label

```text
Code: M01
Name: Milk
Price: Rs 30

Code: B01
Name: Bread
Price: Rs 40
```
**Anita (EN):** I know the milk is in my basket, but how will the billing software know its price?
**Anita (HI):** Milk basket में है, लेकिन billing software को price कैसे पता चलेगी?
**Champuter (EN):** A product has several related attributes: a unique product code, a display name and a price. The code is like a roll number in a classroom. Two products can have a similar name but the shop must be able to identify the exact product. Let us group the three attributes in a fixed record.
**Champuter (HI):** Product में कई related attributes हैं: unique code, display name और price। Code classroom के roll number की तरह है। दो products के नाम मिलते-जुलते हो सकते हैं, पर shop को सही product पहचानना है। तीन attributes का fixed record बनाते हैं।

## Tuples and unpacking / Tuples और unpacking
Execute: tuple-unpack (actual Python)
**Champuter (EN):** A tuple is an ordered collection whose slots cannot be reassigned after it is created. Here position zero means the code, one means name, two means price. Tuple unpacking assigns these values to meaningful names, reducing confusing indexes. A single-element tuple needs a comma. Tuples can contain duplicates, and may contain mutable objects, even though the tuple slots themselves are immutable.
**Champuter (HI):** Tuple एक ordered collection है जिसकी slots बनने के बाद reassign नहीं हो सकतीं। Position zero code है, one name, two price। Tuple unpacking values को meaningful variables में देता है, जिससे index का confusion कम होता है। Single element tuple में comma चाहिए। Tuple duplicates और mutable objects भी रख सकता है, लेकिन tuple की slots immutable हैं।
**Anita (EN):** Could we change product[2] directly to forty?
**Anita (HI):** क्या product के index two को सीधे forty कर सकते हैं?
Execute: tuple-error (actual Python)
**Champuter (EN):** Python raises TypeError. For now replace the complete tuple when a price changes. In part two we will deliberately revisit this design using a Product class.
**Champuter (HI):** Python TypeError देगा। अभी price बदलने पर पूरा tuple replace करेंगे। Part two में Product class से इसी design को बेहतर बनाएंगे।

## Product catalogue — list of tuples / Product catalogue — list of tuples
Execute: 05_tuples (actual Python)
**Champuter (EN):** The outer list holds multiple product records. Each tuple has the same structure. At each iteration Python unpacks one tuple into code, name and price. Displaying the entire catalogue requires visiting each product. Searching by a code requires comparing records until we find a match or reach the end. With one thousand products, an absent code may require one thousand comparisons.
**Champuter (HI):** Outer list कई product records रखती है। हर tuple की structure समान है। हर iteration में tuple code, name और price में unpack होता है। पूरा catalogue दिखाने के लिए हर product visit होगा। Code search करते समय matching record मिलने तक या list खत्म होने तक comparison होगा। हजार products में missing code के लिए हजार comparisons हो सकते हैं।
On screen: Sequential search

```text
M01 → B01 → T01 → E01
Find B01: two comparisons
Find X99: four comparisons
Worst-case search: O(n)
```
**Anita (EN):** Is there a structure where the product code itself is the way to reach its record?
**Anita (HI):** क्या कोई structure है जिसमें product code से सीधे record मिलता हो?

## Dictionary — keys and values / Dictionary — keys और values
On screen: Code → record

```text
M01  →  ('Milk', 30)
B01  →  ('Bread', 40)
T01  →  ('Butter', 55)
E01  →  ('Eggs', 60)
```
**Champuter (EN):** A dictionary associates unique hashable keys with values. Here the code is the key, and the value is a tuple of name and price. The code is not a position. In modern Python dictionaries preserve insertion order, but we retrieve by key rather than by numerical position. Unlike the list, average-case lookup by a key is constant time. It is not a promise that every operation takes constant time.
**Champuter (HI):** Dictionary unique hashable keys को values से जोड़ती है। यहाँ code key है और name, price का tuple value है। Code position नहीं है। आधुनिक Python में dictionary insertion order रखती है, लेकिन access key से होता है, numerical position से नहीं। Average case में key lookup constant time है। इसका मतलब हर operation constant time नहीं है।
Execute: 06_catalogue_dict (actual Python)
**Champuter (EN):** Square bracket lookup for a missing key raises KeyError. Get with a default returns our chosen value instead. We should validate a product code before adding it to the cart.
**Champuter (HI):** Missing key को square bracket से access करने पर KeyError आता है। Get में default देने से हमारी चुनी value मिलती है। Cart में जोड़ने से पहले product code validate करेंगे।

## Dictionary operations / Dictionary operations
Execute: dict-methods (actual Python)
**Champuter (EN):** Assigning to a new key creates an entry. Assigning to an existing key replaces the associated value without adding a duplicate key. Keys returns keys; values returns values; items returns key-value pairs. Membership with in checks keys. Delete removes the key and its association. We shall use items for billing because it gives both the product code and quantity.
**Champuter (HI):** नई key को assign करने से entry बनती है। Existing key पर assign करने से value replace होती है, duplicate key नहीं बनती। Keys, values और items क्रमशः keys, values और key-value pairs देते हैं। In keys check करता है। Del key और association हटाता है। Bill में items इस्तेमाल करेंगे क्योंकि code और quantity दोनों चाहिए।

## First bill — list of product codes / पहला bill — product codes की list
Execute: 07_bill_list (actual Python)
**Champuter (EN):** Keep the basket as a list of product codes, not names. The catalogue provides the name and price. Start total at zero, outside the loop. For each code, get the corresponding record, then add its price to the running total. Because milk occurs twice, its price is added twice. This makes one hundred rupees for our three items.
**Champuter (HI):** Basket में names की जगह product codes रखें। Catalogue से name और price मिलेंगे। Loop के बाहर total zero से शुरू करें। हर code का record निकालें और price running total में जोड़ें। Milk दो बार है तो price दो बार जुड़ती है। तीन items का bill सौ रुपये बना।
- Visual action: algorithmStep — Item 1
- Visual action: algorithmStep — Item 2
- Visual action: algorithmStep — Item 3
- Visual action: wait — 

## Why count quantities instead of repeating codes? / Repeated codes की जगह quantity क्यों?
On screen: Two designs

```text
cart = ['M01','B01','M01']
vs.
cart = {'M01': 2, 'B01': 1}
```
**Anita (EN):** What if a restaurant buys a hundred cartons of milk? Do we have to store the code a hundred times?
**Anita (HI):** अगर restaurant सौ milk packets खरीदे तो क्या सौ बार code रखना होगा?
**Champuter (EN):** A bill needs quantity per product, not the order in which each individual unit was picked up. We can represent each distinct code by a dictionary key and store its quantity as the value. This stores one entry per distinct product. We are changing the data structure to match the operations required by the application.
**Champuter (HI):** Bill को हर product की quantity चाहिए, हर unit उठाने का क्रम नहीं। हर distinct code को dictionary key और quantity को value बनाते हैं। अब हर distinct product की एक entry होगी। Application के operations के अनुसार data structure बदल रहे हैं।

## Counting quantities — first if, then get / Quantity count — पहले if, फिर get
Execute: if-get (actual Python)
**Champuter (EN):** For a known code, increase the existing number. For a new code, assign one. This is a counting pattern you will use in many programs: attendance, sales reports, word counts and frequency analysis. Get expresses the same idea in one line: use the previous value if present, otherwise start at zero, then add one. Get itself does not insert a key; the assignment does.
**Champuter (HI):** Known code हो तो existing number बढ़ाएं, new code हो तो one assign करें। Counting pattern attendance, sales report, word count और frequency analysis में काम आएगा। Get यही बात एक line में कहता है: पिछली value मिले तो उसे लें, नहीं तो zero, फिर one जोड़ें। Get खुद key insert नहीं करता; assignment करता है।
Execute: 08_quantities (actual Python)
- Visual action: algorithmStep — Scan 1
- Visual action: algorithmStep — Scan 2
- Visual action: algorithmStep — Scan 3

## Remove and change quantities / Quantity बदलना और हटाना
On screen: Cart invariants

```text
Known product code
Quantity must be a positive integer
Zero → remove the entry
Negative or invalid → reject
```
**Champuter (EN):** When we reduce quantity to zero, we delete the key. We do not keep empty product entries. Never permit negative quantities. For a change operation, zero is a deliberate request to remove. For an add operation, quantity must be positive. These small decisions are business rules: without them the total can become meaningless. There is no stock check yet; this is part one's basic cart.
**Champuter (HI):** Quantity zero हो जाए तो key delete करें। Empty product entries नहीं रखेंगे। Negative quantity न दें। Change operation में zero remove का संकेत है, add operation में positive quantity जरूरी है। ये छोटे decisions business rules हैं, नहीं तो total गलत हो सकता है। Stock check अभी नहीं है; यह part one का basic cart है।
Execute: delete-zero (actual Python)

## An itemized bill / Itemized bill
Execute: 09_itemized_bill (actual Python)
**Champuter (EN):** Now items gives us the code and the quantity at the same time. Get the product tuple by code. Use price multiplied by quantity for the line amount. Then accumulate each line amount once. The total is sixty plus forty, which equals one hundred. A quantity dictionary also lets us distinguish total units from the number of different product codes: sum of values versus length of the dictionary.
**Champuter (HI):** अब items code और quantity एक साथ देता है। Code से product tuple निकालें। Price times quantity से line amount मिलता है। फिर हर line amount एक बार total में जोड़ें। Sixty plus forty बराबर one hundred। Quantity dictionary से total units और अलग-अलग codes भी अलग समझते हैं: values का sum बनाम dictionary की length।
On screen: Bill

```text
Product   Qty   Rate   Amount
Milk       2     30      60
Bread      1     40      40
                         100
```
- Visual action: wait — 

## Organise the cart into functions / Cart को functions में व्यवस्थित करें
On screen: Functions

```text
add_item(cart, code, quantity)
set_quantity(cart, code, quantity)
total(cart)
show_bill(cart)
main()
```
**Champuter (EN):** Our program now has several responsibilities. Instead of one huge block, put each operation in its own function. Add validates the code and a positive integer, changes the quantity, and returns whether it succeeded. Set quantity replaces a quantity or removes the entry when zero. Total calculates a number without printing anything. Show bill displays the result. The main function coordinates user input. Since the dictionary is mutable, these functions receive a reference and can modify the caller's cart. Returning false means validation failed; the cart remains unchanged.
**Champuter (HI):** Program में कई responsibilities आ गई हैं। एक बड़ा block लिखने की जगह हर operation का अपना function। Add code और positive integer validate करके quantity बदलता है और success return करता है। Set quantity replace करता है या zero पर entry हटाता है। Total सिर्फ calculation करता है, print नहीं। Show bill display करता है। Main user input संभालता है। Dictionary mutable है, इसलिए functions reference पाकर caller का cart बदल सकते हैं। False का मतलब validation fail, cart unchanged।
On screen: Validation: add_item

```text
if code not in PRODUCTS or type(quantity) is not int or quantity <= 0:
    return False
cart[code] = cart.get(code, 0) + quantity
return True
```
**Anita (EN):** Why is it useful to return True or False?
**Anita (HI):** True या False return क्यों करना चाहिए?
**Champuter (EN):** The caller can display a suitable message. The data operation is separate from the user interface. We can also test the function directly without typing menu choices.
**Champuter (HI):** Caller सही message दिखा सकता है। Data operation user interface से अलग है। Menu choices type किए बिना function test भी कर सकते हैं।

## Execute the complete basic cart / पूरा basic cart चलाएं
On screen: Menu-driven CLI

```text
A   Add product
Q   Set quantity (0 removes)
B   Show bill
X   Exit
```
**Champuter (EN):** We have reached version one. The catalogue has milk, bread, butter and eggs. I choose A to add two milk packets, then A to add one bread. B displays the bill. Now I try an unknown code, and the application refuses it. I change bread to zero, watch the bill become sixty, then add bread back. We are actually executing the complete Python source, with the same inputs you can type on your computer.
**Champuter (HI):** हम version one तक पहुँचे हैं। Catalogue में milk, bread, butter और eggs हैं। A से दो milk packets, फिर A से एक bread जोड़ता हूँ। B bill दिखाता है। अब unknown code डालता हूँ, application उसे reject करता है। Bread की quantity zero करके bill sixty देखते हैं, फिर bread वापस जोड़ते हैं। पूरा Python source असल में execute हो रहा है; यही inputs अपने computer पर दे सकते हो।
Execute: 10_basic_cart (actual Python)
On screen: Final bill

```text
Milk    2    30     60
Bread   1    40     40
Total: Rs 100
Unknown codes rejected
```
**Anita (EN):** If I close the program now, is the cart saved?
**Anita (HI):** अब program बंद करूं तो cart save रहेगा?
**Champuter (EN):** No. It is stored in memory only. We will save it in JSON in part three, after converting the cart to objects. No money is charged and no real order is placed by this program.
**Champuter (HI):** नहीं। अभी cart memory में है। Part three में objects बनाने के बाद JSON में save करेंगे। इस program में real payment या real order नहीं होता।

## AI preview — learn a pattern from baskets / AI preview — पुराने baskets में pattern
On screen: Illustrative purchase history

```text
1: Milk + Bread + Butter
2: Milk + Bread + Butter
3: Milk + Bread + Eggs
4: Bread + Butter

Current: Milk + Bread
```
**Anita (EN):** A shopkeeper might suggest butter when I buy milk and bread. Can code find that suggestion from previous purchases?
**Anita (HI):** Milk और bread खरीदने पर दुकानदार butter suggest कर सकता है। क्या code पुराने purchases से यह suggestion खोज सकता है?
**Champuter (EN):** We will make a tiny demonstration with invented baskets. Look only at the three previous baskets containing both milk and bread. Count the other product codes in those baskets using the same dictionary counting pattern we just learned. Butter occurs twice and eggs once. Because we are using unique codes within each example basket, each product is counted once per matching purchase. This is a very simple data-driven recommendation, not a trained AI model or a guarantee that a customer will buy butter.
**Champuter (HI):** हम invented baskets से छोटा demonstration बनाएंगे। केवल उन तीन पुराने baskets को देखें जिनमें milk और bread दोनों हैं। उनमें बाकी product codes को वही dictionary counting pattern से गिनें। Butter दो बार और eggs एक बार आता है। Example baskets में codes unique हैं, इसलिए हर product हर matching purchase में एक बार गिना जाएगा। यह सरल data-driven recommendation है, trained AI model या खरीदारी की guarantee नहीं।
Execute: 11_ai_preview (actual Python)
On screen: Recommendation preview

```text
Butter: 2 of 3 matching baskets
Eggs:    1 of 3 matching baskets

Later: generalize to any cart using sets and order history.
```
**Champuter (EN):** This preview is intentionally fixed to milk and bread. We will build a general recommendation engine in part five, with saved orders and real collection operations. It will have evidence for each suggestion, and it must not recommend out-of-stock items.
**Champuter (HI):** यह preview जानबूझकर milk और bread के लिए fixed है। Part five में saved orders और collection operations से general recommendation engine बनाएंगे। वह हर suggestion का evidence बताएगा और out-of-stock item recommend नहीं करेगा।

## Test the program yourself / Program को test करें
On screen: Normal and exceptional cases

```text
Empty cart → total 0
Add M01 twice → quantity 2
Add B01 once → total 100
Set M01 to 0 → only Bread
X99, -1, non-integer → reject
```
**Champuter (EN):** Never test only a successful case. A program must behave correctly on empty input, invalid codes, negative quantities, and repeated additions. The source includes automated unit tests for the functions. The tests check behaviour, not how pretty the messages look. Run them in your terminal. If you change the program, run the tests again.
**Champuter (HI):** सिर्फ successful case test मत करो। Empty input, invalid codes, negative quantities और repeated additions भी सही होने चाहिए। Source में functions के automated unit tests हैं। Tests behaviour check करते हैं, messages की सुंदरता नहीं। Terminal में चलाएं और code बदलने पर फिर test करें।
On screen: Run automated tests

```text
python -m unittest discover -s tests -v
```

## Predict before executing / Execute करने से पहले predict करें
On screen: Code → output

```text
cart = {'M01': 2}
cart['M01'] = cart.get('M01', 0) + 1
cart['B01'] = cart.get('B01', 0) + 1
print(len(cart), sum(cart.values()))
```
- Visual action: wait — 
**Champuter (EN):** Think carefully: the dictionary has two keys, but four total units. The output is two, four.
**Champuter (HI):** सोचो: dictionary में दो keys हैं, लेकिन चार units। Output two, four होगा।
On screen: Output → code

```text
Expected: 100
cart = {'M01': 2, 'B01': 1}
prices = {'M01': 30, 'B01': 40}
Which expression gives the total?
A. len(cart)
B. sum(cart.values())
C. sum(prices[k]*cart[k] for k in cart)
```
- Visual action: wait — 
**Champuter (EN):** Option C multiplies the unit price by quantity for each product, then sums the amounts. The other expressions count different things. There are ten code-to-output questions and ten output-to-code questions in the lesson portal. Try them without copying answers.
**Champuter (HI):** Option C हर product की unit price और quantity multiply करके amounts जोड़ता है। बाकी expressions दूसरी चीजें count करते हैं। Lesson portal पर दस code-to-output और दस output-to-code questions हैं। Answers copy किए बिना solve करो।

## Build a better version / अपना बेहतर version बनाएं
On screen: Programming assignments

```text
A1 Build a list from N items
A2 Count products
A3 Lookup by code
A4 Calculate total bill
A5 Change quantities safely
A6 Count co-purchases
```
**Champuter (EN):** Do the assignments after running the lesson programs. Each problem has sample input, expected output and additional tests. Attempt it first, then compare with the reference program. Report your scores, completed assignments and doubts to Champak using the WhatsApp report link in the lesson page. Your message opens for review; nothing is sent automatically.
**Champuter (HI):** Lesson programs चलाने के बाद assignments करो। हर problem के sample inputs, expected outputs और additional tests हैं। पहले खुद attempt करो, फिर reference program से compare करो। Lesson page के WhatsApp report link से scores, completed assignments और doubts Champak को भेजो। Message review के लिए खुलेगा, automatically send नहीं होगा।

## Why our next step is a Product class / अगले भाग में Product class क्यों?
On screen: Product requirements grow

```text
('M01','Milk',30,'Dairy','500 ml',...)
What is record[4]?
Where do we validate price?
Where does product behavior belong?
```
**Anita (EN):** We can keep adding fields to these tuples, but will everyone remember what the fourth or fifth field means?
**Anita (HI):** Tuples में fields बढ़ाते जाएंगे, लेकिन हर किसी को चौथा और पांचवां field याद रहेगा?
**Champuter (EN):** We have a working basic application, but changing the product structure will become harder. Dictionaries with named fields could help, but a class brings data and related behaviour together. In part two we will transform exactly this cart into Product, ProductCatalogue, CartItem and ShoppingCart classes. Collections will still be essential. We will not throw today's work away.
**Champuter (HI):** Basic application चल रहा है, लेकिन product structure बदलना कठिन होगा। Named fields वाली dictionary मदद कर सकती है, लेकिन class data और related behaviour साथ रखती है। Part two में इसी cart को Product, ProductCatalogue, CartItem और ShoppingCart classes में बदलेंगे। Collections तब भी जरूरी होंगी। आज का काम फेंकेंगे नहीं।

## Formal academic summary / औपचारिक अकादमिक सारांश
On screen: Formal academic summary

```text
LIST: ordered, mutable, duplicates; index access
TUPLE: ordered, immutable slots; index access
DICT: unique hashable keys, mutable, insertion-ordered
SET: unique hashable elements; detailed in Part 3
```
**Champuter (EN):** Formally, a collection is an object that organizes multiple elements or associations for processing. A list represents a mutable sequence, a tuple represents an immutable sequence of references, and a dictionary represents a mutable mapping from unique hashable keys to values. A set represents unique hashable elements; we will introduce its operations in part three. Lists and tuples allow duplicates. Dictionaries may have duplicate values but not duplicate keys. Python's modern dictionaries preserve insertion order; sets do not guarantee an iteration order.
**Champuter (HI):** औपचारिक रूप से collection ऐसा object है जो processing के लिए multiple elements या associations व्यवस्थित करता है। List mutable sequence है, tuple references की immutable sequence है, dictionary unique hashable keys से values तक mutable mapping है। Set unique hashable elements रखता है; operations part three में होंगे। List और tuple duplicates रख सकते हैं। Dictionary में values repeat हो सकती हैं, keys नहीं। आधुनिक Python dictionaries insertion order रखती हैं; sets का iteration order guaranteed नहीं है।
On screen: Efficiency and data modelling

```text
List index: O(1)
List search: O(n)
List append: amortized O(1)
Dict key lookup: O(1) average
Bill (k distinct products): O(k)
Use a collection based on required operations
```
**Champuter (EN):** Index access and dictionary lookup solve different problems. List membership can scan n elements. Append is amortized constant time. Dictionary lookup is constant time on average. Our itemized bill visits k distinct products, so its running time is linear in k, given average dictionary lookup. Data modelling means choosing the representation that matches the operations. In this lesson we used a list for sequence, tuples for fixed records, and dictionaries for catalogue and quantities. The completed cart lives in RAM. Next, we will add object-oriented structure, then permanent storage.
**Champuter (HI):** Index access और dictionary lookup अलग समस्याएं solve करते हैं। List membership n elements scan कर सकती है। Append amortized constant time है। Dictionary lookup average में constant time है। हमारा itemized bill k distinct products visit करता है, average dictionary lookup मानकर time O(k) है। Data modelling का अर्थ required operations के अनुसार representation चुनना है। आज list sequence के लिए, tuple fixed record के लिए, dictionary catalogue और quantity के लिए इस्तेमाल हुई। Cart अभी RAM में है; अगले भाग में object-oriented structure और फिर permanent storage आएगी।
On screen: The takeaway

```text
Requirements drive data structures.
Data structures enable algorithms.
Algorithms make useful applications.
```
**Champuter (EN):** You have not merely learned three Python collections. You have used them to build an application. Keep your version one program. We will transform it into an object-oriented application in the next episode. Namaskar, and happy programming.
**Champuter (HI):** आपने केवल तीन Python collections नहीं सीखीं। आपने उनका उपयोग करके application बनाया है। अपना version one program संभाल कर रखो। अगले episode में इसे object-oriented application बनाएंगे। नमस्कार, और happy programming।

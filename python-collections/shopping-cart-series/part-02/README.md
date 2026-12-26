# Intelligent Shopping Cart — Part 2: OOP

Refactor the procedural Part 1 shopping cart into Product, ProductCatalogue, CartItem and ShoppingCart classes. The same catalogue is shared by independent Anita and Basanti carts; each owns a separate items dictionary. V2 uses integer rupee prices, synthetic purchase baskets and RAM-only storage. No stock checking, real orders or payment, trained model, or persistent storage yet. Part 3 addresses inventory, sets and JSON persistence.

## Run

Run programs/01_procedural_cart.py through programs/09_recommendations.py in order. Run the menu-driven application:

    python programs/10_oop_cart.py

A add, Q quantity (0 removes), B bill, S switch customer, R recommendations, L catalogue, X exit. The 11_self_test.py scenario runs directly, and the automated suite:

    python -m unittest discover -s tests -v

## Resources

- [Student lesson](https://programmer-s-picnic.github.io/json-images/python-collections/shopping-cart-series/part-02/)
- screenplay.md: bilingual 25-scene screenplay; 49.5-minute pacing estimate, not measured playback.
- videos/: English and Hinglish Classroom2 production projects; actual Python runs with expected output checked in CPython. Play in Classroom2 and approve only trusted teacher-authored code.
- questions/: 10 code-to-output and 10 output-to-code questions per language.
- assignments/: six challenges, reference solutions and test cases.
- thumbnails/: English/Hinglish art.
- youtube-metadata.md: title, description, tags.

Videos are not uploaded to YouTube yet. Student-facing pages deliberately omit production JSON and studio download links. Assessment results are stored on the student's browser; the WhatsApp report is opened for review, not sent automatically.

# Intelligent Shopping Cart — Part 1

Part 1 of the six-part Learn With Champak flagship project. No OOP yet: build a procedural cart, then motivate the Product class in Part 2. Start with a physical basket, add a list, fixed tuple records, a catalogue dictionary and a quantity dictionary. The working application handles quantity validation and itemised billing. The final sample demonstrates a small data-driven recommendation using **fictional** past purchases; it is deliberately separate from the V1 menu.

## Run
Use Python 3. Run programs/01_variables.py through programs/11_ai_preview.py individually. Run the application with:

    python programs/10_basic_cart.py

A adds a product, Q sets quantity (0 removes), B displays a bill, X exits. Use product codes M01, B01, T01, E01. Whole rupees, one customer, no stock checking or permanent storage yet.

    python -m unittest discover -s tests -v

## Lesson
- [Student portal](https://programmer-s-picnic.github.io/json-images/python-collections/shopping-cart-series/part-01/)
- screenplay.md: bilingual master scene plan; intended for reuse in the full course.
- videos/: Classroom2 production projects. Open in Classroom2 Studio and approve only trusted teacher-authored code.
- questions/: 10 code-to-output and 10 output-to-code questions in English and Hinglish.
- assignments/: 6 programming challenges with reference solutions and verified cases.
- thumbnails/: English and Hinglish YouTube artwork.
- youtube-metadata.md: titles, descriptions and tags.

The portal intentionally does not link to the production JSONs or studio. Videos are not yet uploaded to YouTube.

## Part 2
Refactor this same catalogue and cart into Product, ProductCatalogue, CartItem and ShoppingCart classes. Sets, inventory and JSON persistence follow in Part 3.

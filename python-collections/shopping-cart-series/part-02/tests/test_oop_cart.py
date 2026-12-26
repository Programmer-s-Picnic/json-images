import sys
import unittest
from pathlib import Path
from importlib import import_module
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "programs"))
app = import_module("10_oop_cart")

class OOPCartTests(unittest.TestCase):
    def setUp(self):
        self.cat = app.make_catalogue()
        self.cart = app.ShoppingCart(self.cat)

    def test_product(self):
        self.assertEqual(self.cat.find("M01").details(), "M01 Milk Rs 30")
        self.assertEqual(self.cat.find("B01").price, 40)

    def test_product_validation(self):
        with self.assertRaises(ValueError):
            app.Product("Z", "Test", -10)
        with self.assertRaises(ValueError):
            app.Product("Z", "Test", True)

    def test_duplicate_and_unknown(self):
        self.assertFalse(self.cat.add_product(app.Product("M01", "Other", 1)))
        self.assertEqual(self.cat.find("M01").name, "Milk")
        self.assertIsNone(self.cat.find("X99"))

    def test_empty(self):
        self.assertEqual(self.cart.total(), 0)

    def test_add_and_bill(self):
        self.assertTrue(self.cart.add_item("M01"))
        self.assertTrue(self.cart.add_item("M01"))
        self.assertTrue(self.cart.add_item("B01"))
        self.assertEqual(self.cart.items["M01"].quantity, 2)
        self.assertEqual(self.cart.total(), 100)

    def test_set_and_remove(self):
        self.cart.add_item("M01", 2)
        self.assertTrue(self.cart.set_quantity("M01", 3))
        self.assertEqual(self.cart.total(), 90)
        self.assertTrue(self.cart.set_quantity("M01", 0))
        self.assertEqual(self.cart.total(), 0)

    def test_invalid_unchanged(self):
        self.cart.add_item("M01", 2)
        for code, quantity in [("X99", 1), ("M01", -1), ("M01", 1.5), ("M01", True)]:
            self.assertFalse(self.cart.add_item(code, quantity))
            self.assertFalse(self.cart.set_quantity(code, quantity))
        self.assertFalse(self.cart.add_item("M01", 0))
        self.assertEqual(self.cart.total(), 60)

    def test_independent_carts(self):
        other = app.ShoppingCart(self.cat)
        self.cart.add_item("M01", 2)
        other.add_item("M01", 5)
        self.assertIs(self.cart.catalogue, other.catalogue)
        self.assertIs(self.cart.items["M01"].product, other.items["M01"].product)
        self.assertIsNot(self.cart.items["M01"], other.items["M01"])
        self.cart.set_quantity("M01", 0)
        self.assertEqual(other.total(), 150)

    def test_recommendations(self):
        self.cart.add_item("M01", 2)
        self.cart.add_item("B01")
        self.assertEqual(app.recommend(self.cart, app.PAST_BASKETS), (3, {"T01": 2, "E01": 1}))

    def test_recommendation_edge_cases(self):
        self.assertEqual(app.recommend(self.cart, app.PAST_BASKETS), (0, {}))
        self.cart.add_item("M01")
        self.assertEqual(app.recommend(self.cart, [("M01", "T01", "T01", "Z99")]), (1, {"T01": 1}))
        self.assertEqual(app.recommend(self.cart, [("B01",)]), (0, {}))

    def test_cart_item_validation(self):
        with self.assertRaises(ValueError):
            app.CartItem(self.cat.find("M01"), 0)

if __name__ == "__main__":
    unittest.main()

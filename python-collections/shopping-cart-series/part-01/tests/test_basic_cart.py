import sys
import unittest
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "programs"))
from importlib import import_module
app = import_module("10_basic_cart")

class CartTest(unittest.TestCase):
    def setUp(self):
        self.cart = {}

    def test_empty(self):
        self.assertEqual(app.total(self.cart), 0)

    def test_add(self):
        self.assertTrue(app.add_item(self.cart, "M01"))
        self.assertTrue(app.add_item(self.cart, "M01"))
        self.assertEqual(self.cart, {"M01": 2})

    def test_bill(self):
        app.add_item(self.cart, "M01", 2)
        app.add_item(self.cart, "B01")
        self.assertEqual(app.total(self.cart), 100)

    def test_invalid_add(self):
        for code, qty in [("X99", 1), ("M01", 0), ("M01", -2), ("M01", 2.5), ("M01", True)]:
            self.assertFalse(app.add_item(self.cart, code, qty))
        self.assertEqual(self.cart, {})

    def test_set(self):
        app.set_quantity(self.cart, "M01", 2)
        app.set_quantity(self.cart, "M01", 3)
        self.assertEqual(app.total(self.cart), 90)

    def test_remove(self):
        app.add_item(self.cart, "M01")
        self.assertTrue(app.set_quantity(self.cart, "M01", 0))
        self.assertEqual(self.cart, {})

    def test_invalid_change_preserves_cart(self):
        app.add_item(self.cart, "M01")
        self.assertFalse(app.set_quantity(self.cart, "M01", -1))
        self.assertFalse(app.set_quantity(self.cart, "X99", 1))
        self.assertEqual(self.cart, {"M01": 1})

if __name__ == "__main__":
    unittest.main()

import unittest
from shopping_cart import (
    CATALOGUE, INITIAL_STOCK, DEMO_BASKETS, add_item, set_quantity,
    cart_lines, bill_total, checkout, recommend,
)


class ShoppingCartTests(unittest.TestCase):
    def setUp(self):
        self.catalogue = dict(CATALOGUE)
        self.stock = dict(INITIAL_STOCK)
        self.cart = {}
        self.receipts = []
        self.baskets = list(DEMO_BASKETS)

    def add(self, code, quantity=1):
        add_item(self.cart, self.catalogue, self.stock, code, quantity)

    def test_repeated_additions(self):
        self.add("M01", 1)
        self.add("M01", 2)
        self.assertEqual(self.cart, {"M01": 3})

    def test_bill(self):
        self.add("M01", 2)
        self.add("B01")
        self.assertEqual(bill_total(cart_lines(self.cart, self.catalogue)), 100)

    def test_zero_removes(self):
        self.add("B01")
        set_quantity(self.cart, self.catalogue, self.stock, "B01", 0)
        self.assertEqual(self.cart, {})

    def test_reject_unknown_product(self):
        with self.assertRaises(ValueError):
            self.add("BAD")
        self.assertEqual(self.cart, {})

    def test_reject_zero_negative_noninteger_and_bool_additions(self):
        for amount in (0, -1, 1.5, True):
            with self.subTest(amount=amount):
                with self.assertRaises(ValueError):
                    self.add("M01", amount)

    def test_reject_out_of_stock_or_excess_quantity(self):
        for code, qty in (("A01", 1), ("M01", 13)):
            with self.assertRaises(ValueError):
                self.add(code, qty)
        self.assertEqual(self.cart, {})

    def test_reject_excess_after_repeated_addition(self):
        self.add("M01", 10)
        with self.assertRaises(ValueError):
            self.add("M01", 3)
        self.assertEqual(self.cart["M01"], 10)

    def test_cancel_or_edit_does_not_change_stock(self):
        before = dict(self.stock)
        self.add("M01", 2)
        set_quantity(self.cart, self.catalogue, self.stock, "M01", 1)
        self.assertEqual(self.stock, before)

    def test_checkout_preserves_snapshot_and_learns(self):
        self.add("M01", 2)
        self.add("B01")
        receipt = checkout(self.cart, self.catalogue, self.stock, self.receipts, self.baskets)
        self.assertEqual(receipt[2], 100)
        self.assertEqual(self.stock["M01"], 10)
        self.assertEqual(self.stock["B01"], 7)
        self.assertEqual(self.cart, {})
        self.assertEqual(self.baskets[-1], ("M01", "B01"))
        self.catalogue["M01"] = ("Milk", 999, "Dairy")
        self.assertEqual(receipt[1][0][2], 30)

    def test_checkout_revalidates_all_lines_atomically(self):
        self.add("M01", 2)
        self.add("B01", 2)
        self.stock["B01"] = 0
        before = dict(self.stock)
        with self.assertRaises(ValueError):
            checkout(self.cart, self.catalogue, self.stock, self.receipts, self.baskets)
        self.assertEqual(self.stock, before)
        self.assertEqual(self.cart, {"M01": 2, "B01": 2})
        self.assertEqual(self.receipts, [])
        self.assertEqual(self.baskets, list(DEMO_BASKETS))

    def test_empty_checkout(self):
        with self.assertRaises(ValueError):
            checkout(self.cart, self.catalogue, self.stock, self.receipts, self.baskets)

    def test_recommendations_explained(self):
        self.add("M01", 2)
        self.add("B01")
        self.assertEqual(recommend(self.cart, self.catalogue, self.stock, self.baskets),
                         [("T01", 2, 3), ("E01", 1, 3)])

    def test_recommendations_exclude_unavailable_and_already_selected(self):
        self.add("M01")
        self.add("B01")
        self.stock["T01"] = 0
        self.assertEqual(recommend(self.cart, self.catalogue, self.stock, self.baskets),
                         [("E01", 1, 3)])

    def test_repeated_item_in_basket_counts_once(self):
        self.add("M01")
        self.assertEqual(recommend(self.cart, self.catalogue, self.stock,
                                   [("M01", "T01", "T01")]),
                         [("T01", 1, 1)])

    def test_no_history_or_empty_cart(self):
        self.assertEqual(recommend(self.cart, self.catalogue, self.stock, self.baskets), [])
        self.add("M01")
        self.assertEqual(recommend(self.cart, self.catalogue, self.stock, []), [])

    def test_recommendation_updates_after_purchase(self):
        self.add("M01")
        self.add("B01")
        self.add("E01")
        checkout(self.cart, self.catalogue, self.stock, self.receipts, self.baskets)
        self.add("M01")
        self.add("B01")
        self.assertEqual(recommend(self.cart, self.catalogue, self.stock, self.baskets),
                         [("E01", 2, 4), ("T01", 2, 4)])

    def test_tie_break_and_limit(self):
        self.add("M01")
        self.assertEqual(recommend(self.cart, self.catalogue, self.stock,
                                   [("M01", "T01"), ("M01", "E01")], 1),
                         [("E01", 1, 2)])


if __name__ == "__main__":
    unittest.main()

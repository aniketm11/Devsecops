import unittest

from app import PRODUCTS, total


class ShopTests(unittest.TestCase):

    def test_total_for_laptop_and_keyboard(self):
        result = total([PRODUCTS[0], PRODUCTS[2]])

        self.assertEqual(result, 945)

    def test_headphones_are_listed(self):
        product_names = [
            product["name"]
            for product in PRODUCTS
        ]

        self.assertIn("Headphones", product_names)


if __name__ == "__main__":
    unittest.main()
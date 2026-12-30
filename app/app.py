"""Secure Shop application for the DevSecOps project."""

import json
import os
from http.server import BaseHTTPRequestHandler, HTTPServer

VERSION = os.environ.get("VERSION", "dev")

PRODUCTS = [
    {"name": "Laptop", "price": 750},
    {"name": "Headphones", "price": 95},
    {"name": "Keyboard", "price": 195},
]


def total(items):
    """Calculate the total price of selected products."""
    return sum(item["price"] for item in items)


class Handler(BaseHTTPRequestHandler):

    def do_GET(self):

        if self.path == "/health":
            body = json.dumps({
                "status": "ok",
                "version": VERSION
            }).encode()

            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
            return

        if self.path == "/" or self.path.startswith("/?"):

            products_html = "".join(
                f"<li>{product['name']} - ${product['price']}</li>"
                for product in PRODUCTS
            )

            html = f"""
            <!DOCTYPE html>
            <html>
            <head>
                <title>Secure Shop</title>
            </head>
            <body>
                <h1>Secure Shop</h1>
                <p>DevSecOps demo application</p>
                <p>Version: {VERSION}</p>
                <ul>{products_html}</ul>
            </body>
            </html>
            """

            body = html.encode()

            self.send_response(200)
            self.send_header(
                "Content-Type",
                "text/html; charset=utf-8"
            )
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
            return

        self.send_error(404)

    def log_message(self, fmt, *args):
        print(
            "%s - %s" %
            (self.address_string(), fmt % args)
        )


if __name__ == "__main__":
    server = HTTPServer(("0.0.0.0", 8000), Handler)
    print("Secure Shop running on port 8000")
    server.serve_forever()

import json
import threading
import unittest
import urllib.error
import urllib.request
from http.server import HTTPServer

from app.main import Handler


class AppTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = HTTPServer(("127.0.0.1", 0), Handler)
        cls.port = cls.server.server_address[1]
        cls.thread = threading.Thread(target=cls.server.serve_forever, daemon=True)
        cls.thread.start()

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.server.server_close()

    def _get(self, path):
        return urllib.request.urlopen(f"http://127.0.0.1:{self.port}{path}", timeout=5)

    def test_health(self):
        with self._get("/health") as resp:
            self.assertEqual(resp.status, 200)
            data = json.load(resp)
        self.assertEqual(data["status"], "ok")

    def test_root(self):
        with self._get("/") as resp:
            self.assertEqual(resp.status, 200)

    def test_not_found(self):
        with self.assertRaises(urllib.error.HTTPError) as ctx:
            self._get("/nope")
        self.assertEqual(ctx.exception.code, 404)


if __name__ == "__main__":
    unittest.main()

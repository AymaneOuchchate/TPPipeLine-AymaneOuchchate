import os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.request import urlopen

ROOT = Path(__file__).resolve().parent
STATIC = {
    "/": ("index.html", "text/html"),
    "/style.css": ("style.css", "text/css"),
    "/app.js": ("app.js", "text/javascript"),
}


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/api/status":
            self.get_backend_status()
            return
        asset = STATIC.get(self.path)
        if asset is None:
            self.send_error(404)
            return
        filename, content_type = asset
        self.reply(200, content_type, (ROOT / filename).read_bytes())

    def get_backend_status(self):
        backend = os.environ.get("BACKEND_URL", "http://backend:8080")
        try:
            with urlopen(backend + "/api/status", timeout=6) as response:
                code, body = response.status, response.read()
        except HTTPError as response:
            with response:
                code, body = response.code, response.read()
        except (URLError, TimeoutError):
            code = 502
            body = b'{"backend":"unavailable","database":"unknown","version":"unknown"}'
        self.reply(code, "application/json", body)

    def reply(self, code, content_type, body):
        self.send_response(code)
        self.send_header("Content-Type", content_type + "; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)


if __name__ == "__main__":
    with ThreadingHTTPServer(("0.0.0.0", 8080), Handler) as server:
        server.serve_forever()

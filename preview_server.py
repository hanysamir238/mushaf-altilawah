#!/usr/bin/env python3
"""Serves the Flutter web build and proxies /mushaf/<page>.jpg from dar-elfajr.com with caching & CORS."""
import http.server
import os
import re
import socketserver
import urllib.request

ROOT_DIR = os.path.dirname(os.path.abspath(__file__))
WEB_DIR = os.path.join(ROOT_DIR, "build", "web")
CACHE_DIR = os.path.join(ROOT_DIR, "scratch", "mushaf_cache")
PORT = int(os.environ.get("PORT", "8080"))

os.makedirs(CACHE_DIR, exist_ok=True)
MUSHAF_RE = re.compile(r"^/mushaf/(\d{1,3})\.jpg(?:\?.*)?$")


class ReusableTCPServer(socketserver.ThreadingTCPServer):
    allow_reuse_address = True


class MushafHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=WEB_DIR, **kwargs)

    def end_headers(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Cross-Origin-Resource-Policy", "cross-origin")
        super().end_headers()

    def do_GET(self):
        match = MUSHAF_RE.match(self.path)
        if match:
            page = int(match.group(1))
            if not (1 <= page <= 604):
                self.send_error(404, "Page out of range")
                return
            cache_path = os.path.join(CACHE_DIR, f"{page}.jpg")
            if not os.path.exists(cache_path):
                src_url = f"https://m2.dar-elfajr.com/public/mushaf/{page}.jpg"
                req = urllib.request.Request(
                    src_url,
                    headers={"User-Agent": "Mozilla/5.0 MushafAlTilawah/1.0"},
                )
                try:
                    with urllib.request.urlopen(req, timeout=20) as resp:
                        data = resp.read()
                    tmp_path = cache_path + ".tmp"
                    with open(tmp_path, "wb") as f:
                        f.write(data)
                    os.replace(tmp_path, cache_path)
                except Exception as exc:
                    self.send_error(502, f"Failed to fetch page {page}: {exc}")
                    return

            with open(cache_path, "rb") as f:
                data = f.read()
            self.send_response(200)
            self.send_header("Content-Type", "image/jpeg")
            self.send_header("Content-Length", str(len(data)))
            self.send_header("Cache-Control", "public, max-age=86400")
            self.end_headers()
            self.wfile.write(data)
            return

        # SPA fallback for clean routes
        rel_path = self.path.split("?", 1)[0].lstrip("/")
        full_path = os.path.join(WEB_DIR, rel_path)
        if rel_path and not os.path.exists(full_path):
            self.path = "/index.html"
        super().do_GET()

    def log_message(self, format, *args):
        pass


if __name__ == "__main__":
    with ReusableTCPServer(("0.0.0.0", PORT), MushafHandler) as httpd:
        print(f"Serving مصحف التلاوة on http://localhost:{PORT}", flush=True)
        httpd.serve_forever()

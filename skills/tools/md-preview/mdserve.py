#!/usr/bin/env python3
"""Serve a directory's .md files, rendered client-side with marked + GitHub CSS."""
import html, json, mimetypes, os, secrets, sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import unquote, urlparse

ROOT = os.path.realpath(sys.argv[1] if len(sys.argv) > 1 else ".")
PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 8765
VENDOR = os.path.join(os.path.dirname(os.path.realpath(__file__)), "vendor")
ASSETS = ("github-markdown.min.css", "marked.min.js", "mermaid.min.js")
IMAGES = (".png", ".jpg", ".jpeg", ".gif", ".svg", ".webp")
# Rejecting other Host values stops DNS rebinding: a website can't read this server through its own domain.
HOSTS = {f"localhost:{PORT}", f"127.0.0.1:{PORT}"}

missing = [a for a in ASSETS if not os.path.isfile(os.path.join(VENDOR, a))]
if missing:
    sys.exit(f"Missing in {VENDOR}: {', '.join(missing)}")

PAGE = """<!doctype html><html><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>{title}</title>
<link rel="stylesheet" href="/_vendor/github-markdown.min.css">
<script src="/_vendor/marked.min.js"></script>
<script src="/_vendor/mermaid.min.js"></script>
<style>body{{margin:0;background:#fff}}@media(prefers-color-scheme:dark){{body{{background:#0d1117}}}}
.markdown-body{{max-width:900px;margin:0 auto;padding:32px 16px}} nav{{font:14px sans-serif;margin-bottom:16px}}</style>
</head><body><article class="markdown-body"><nav><a href="/">index</a> · {title}</nav><div id="c"></div></article>
<script nonce="{nonce}">
const src = {src};
document.getElementById('c').innerHTML = marked.parse(src);
document.querySelectorAll('code.language-mermaid').forEach(el => {{
  const d = document.createElement('div'); d.className = 'mermaid'; d.textContent = el.textContent;
  el.parentElement.replaceWith(d);
}});
mermaid.initialize({{startOnLoad:false, theme: matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'default'}});
mermaid.run();
</script></body></html>"""

# Markdown is rendered unsanitized; this CSP is what stops it running script or sending data anywhere.
CSP = ("default-src 'none'; script-src 'self' 'nonce-{nonce}'; style-src 'self' 'unsafe-inline'; "
       "img-src 'self' data:; font-src 'self' data:; connect-src 'none'; base-uri 'none'; form-action 'none'")


class H(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.headers.get("Host") not in HOSTS:
            return self.fail(403)
        path = unquote(urlparse(self.path).path)
        if path == "/":
            return self.index()
        if path.startswith("/_vendor/") and path[9:] in ASSETS:
            return self.file(os.path.join(VENDOR, path[9:]))
        full = os.path.realpath(os.path.join(ROOT, path.lstrip("/")))
        inside = os.path.commonpath([ROOT, full]) == ROOT
        hidden = any(p.startswith(".") for p in os.path.relpath(full, ROOT).split(os.sep))
        if not inside or hidden or not os.path.isfile(full):
            return self.fail(404)
        if full.endswith(".md"):
            with open(full, encoding="utf-8") as f:
                return self.page(html.escape(path), f.read())
        if full.lower().endswith(IMAGES):
            return self.file(full)
        return self.fail(404)

    def index(self):
        files = []
        for d, dirs, fs in os.walk(ROOT):
            dirs[:] = [x for x in dirs if not x.startswith(".") and x != "node_modules"]
            files += [os.path.relpath(os.path.join(d, f), ROOT) for f in fs if f.endswith(".md")]
        self.page("index", "# Markdown files\n\n" + "\n".join(f"- [{f}](/{f})" for f in sorted(files)))

    def page(self, title, md):
        nonce = secrets.token_urlsafe(16)
        # json.dumps + escape "</" so the markdown can't close the <script> tag
        body = PAGE.format(title=title, nonce=nonce, src=json.dumps(md).replace("</", "<\\/"))
        self.send(200, "text/html; charset=utf-8", body.encode(), nonce)

    def file(self, full):
        with open(full, "rb") as f:
            self.send(200, mimetypes.guess_type(full)[0] or "application/octet-stream", f.read())

    def fail(self, code):
        self.send(code, "text/plain; charset=utf-8", b"")

    def send(self, code, ctype, b, nonce=""):
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(b)))
        self.send_header("Content-Security-Policy", CSP.format(nonce=nonce))
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        self.wfile.write(b)


print(f"http://localhost:{PORT}/  ->  {ROOT}", flush=True)
ThreadingHTTPServer(("127.0.0.1", PORT), H).serve_forever()

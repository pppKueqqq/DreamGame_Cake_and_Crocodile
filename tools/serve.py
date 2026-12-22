"""蛋糕與鱷魚：網頁版本機伺服器（給 Mac / Linux，或有裝 Python 的 Windows）。

只聽 127.0.0.1，其他電腦連不到。
用法：python3 tools/serve.py [連接埠，預設 8060] [--no-browser]
"""
import functools
import http.server
import pathlib
import sys
import webbrowser

args = [a for a in sys.argv[1:] if not a.startswith("--")]
port = int(args[0]) if args else 8060
root = pathlib.Path(__file__).resolve().parent.parent / "web"


class Handler(http.server.SimpleHTTPRequestHandler):
    extensions_map = {
        **http.server.SimpleHTTPRequestHandler.extensions_map,
        ".wasm": "application/wasm",
        ".pck": "application/octet-stream",
    }

    def end_headers(self):
        self.send_header("Cache-Control", "no-cache")
        super().end_headers()


server = http.server.ThreadingHTTPServer(("127.0.0.1", port), functools.partial(Handler, directory=str(root)))
url = f"http://127.0.0.1:{port}/"
print(f"蛋糕與鱷魚 網頁版已啟動：{url}（按 Ctrl+C 關閉）")
if "--no-browser" not in sys.argv:
    webbrowser.open(url)
server.serve_forever()

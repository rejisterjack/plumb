"""Exercise a local relay container, installed CLI, and real callback receiver."""
import os
from pathlib import Path
from queue import Queue
import secrets
import subprocess
import sys
import tempfile
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from threading import Thread
import time
from urllib.request import Request, urlopen

received = Queue()
path = "/callback/?key=a%2Bb&key=b"


class Callback(BaseHTTPRequestHandler):
    def do_POST(self):
        body = self.rfile.read(int(self.headers["Content-Length"]))
        received.put((self.path, self.headers.get("Stripe-Signature"), body))
        self.send_response(202)
        self.end_headers()
        self.wfile.write(b"accepted")


def exercise(cli, relay, env, port):
    args = ["--relay", relay, "--port", str(port), "--path", "qa"]

    def post(body):
        req = Request(relay + "/h/qa" + path, body, {"Stripe-Signature": "fixture"})
        with urlopen(req, timeout=10) as response:
            return response.status, response.headers, response.read()

    def expect(body):
        actual = received.get(timeout=5)
        if actual != (path, "fixture", body):
            raise RuntimeError(f"callback mismatch {actual!r}")

    live = b'{"event":"live"}'
    log = Path(env["HOME"]) / "connect.log"
    with log.open("w") as output:
        client = subprocess.Popen([cli, "connect", *args], env=env,
                                  stdout=output, stderr=subprocess.STDOUT)
        try:
            for _ in range(100):
                if "public:" in log.read_text():
                    break
                if client.poll() is not None:
                    raise RuntimeError(log.read_text())
                time.sleep(0.1)
            else:
                raise TimeoutError(log.read_text())
            status, _, body = post(live)
            if status != 202 or body != b"accepted":
                raise RuntimeError((status, body))
            expect(live)
            subprocess.run([cli, "replay", "--last", "1", "--path", "qa"],
                           check=True, timeout=15, env=env)
            expect(live)
        finally:
            client.terminate()
            try:
                client.wait(timeout=5)
            except subprocess.TimeoutExpired:
                client.kill()
                client.wait()
    offline = b'{"event":"offline"}'
    status, headers, _ = post(offline)
    if status != 200 or headers.get("X-Plumb-Buffered") != "1":
        raise RuntimeError((status, headers))
    subprocess.run([cli, "replay", "--last", "1", *args], check=True, timeout=15, env=env)
    expect(offline)
    print("live callback, socket replay, buffering and offline replay passed")


def main(cli, image):
    with tempfile.TemporaryDirectory(dir="/tmp") as home, ThreadingHTTPServer(
            ("127.0.0.1", 0), Callback) as server:
        env = dict(os.environ, HOME=home, PLUMB_TOKEN=secrets.token_hex(24))
        container = subprocess.check_output(
            ["docker", "run", "-d", "--rm", "-p", "127.0.0.1::8080",
             "-e", "PLUMB_TOKEN", image], text=True, env=dict(os.environ, PLUMB_TOKEN=env["PLUMB_TOKEN"])).strip()
        try:
            addr = subprocess.check_output(["docker", "port", container, "8080/tcp"],
                                           text=True).strip()
            Thread(target=server.serve_forever, daemon=True).start()
            exercise(cli, "http://" + addr, env, server.server_port)
        finally:
            subprocess.run(["docker", "stop", container], check=True)


if __name__ == "__main__":
    main(*sys.argv[1:])

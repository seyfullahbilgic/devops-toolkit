#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
fixture=$(mktemp -d)
server_pid=''
cleanup() {
  if [[ -n $server_pid ]]; then
    kill "$server_pid" 2>/dev/null || true
    wait "$server_pid" 2>/dev/null || true
  fi
  rm -rf -- "$fixture"
}
trap cleanup EXIT
openssl req -x509 -newkey rsa:2048 -nodes -days 1 -subj /CN=localhost \
  -addext subjectAltName=DNS:localhost \
  -keyout "$fixture/local.key" -out "$fixture/local.pem" 2>/dev/null
openssl pkcs12 -export -inkey "$fixture/local.key" -in "$fixture/local.pem" \
  -out "$fixture/local.pfx" -passout pass:
python3 - "$fixture" <<'PY' &
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
import ssl
import sys

directory = Path(sys.argv[1])


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200 if self.path == "/" else 404)
        self.send_header("Content-Length", "4")
        self.end_headers()
        self.wfile.write(b"lab\n")


server = HTTPServer(("127.0.0.1", 0), Handler)
context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
context.load_cert_chain(directory / "local.pem", directory / "local.key")
server.socket = context.wrap_socket(server.socket, server_side=True)
(directory / "port").write_text(str(server.server_port))
server.serve_forever()
PY
server_pid=$!
for ((attempt = 0; attempt < 50; attempt++)); do
  [[ ! -s $fixture/port ]] || break
  sleep 0.1
done
port=$(cat "$fixture/port")
scripts/network/tcp.sh localhost "$port" >/dev/null
CURL_CA_BUNDLE="$fixture/local.pem" scripts/network/http.sh "https://localhost:$port/" >/dev/null
status=0
CURL_CA_BUNDLE="$fixture/local.pem" scripts/network/http.sh "https://localhost:$port/missing" >/dev/null 2>&1 || status=$?
[[ $status == 22 ]]
SSL_CERT_FILE="$fixture/local.pem" scripts/tls/check.sh localhost "$port" >/dev/null 2>&1
printf '\n' | scripts/tls/inspect-pfx.sh "$fixture/local.pfx" >/dev/null 2>&1
printf 'Local TCP, HTTP, TLS and PFX fixtures passed\n'

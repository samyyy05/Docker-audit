#!/usr/bin/env python3
"""Small HTTP service used only for the Docker security audit lab."""

from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import logging
import os
from pathlib import Path

HOST = "0.0.0.0"  # Listen inside the container; host exposure is controlled by Compose.
PORT = int(os.environ.get("PORT", "8080"))
SECRET_FILE = Path("/run/secrets/demo_api_key")
LAB_HOST_MARKER = Path("/host-data/README.txt")

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")


class Handler(BaseHTTPRequestHandler):
    server_version = "DockerAuditDemo"

    def _send_json(self, status: int, payload: dict) -> None:
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self) -> None:  # noqa: N802 - BaseHTTPRequestHandler naming
        path = self.path.split("?", 1)[0]
        if path == "/":
            self._send_json(200, {
                "service": "Docker Security Audit Demo",
                "message": "Application de test ",
                "endpoints": ["/health", "/audit"],
            })
            return
        if path == "/health":
            self._send_json(200, {"status": "ok"})
            return
        if path == "/audit":
            # Values only indicate presence; no secret content is ever returned.
            secret_present = SECRET_FILE.is_file() or bool(os.environ.get("DEMO_API_KEY"))
            self._send_json(200, {
                "uid": os.getuid() if hasattr(os, "getuid") else None,
                "gid": os.getgid() if hasattr(os, "getgid") else None,
                "secret_configured": secret_present,
                "lab_host_marker_mounted": LAB_HOST_MARKER.is_file(),
            })
            return
        self._send_json(404, {"error": "not found"})

    def log_message(self, fmt: str, *args) -> None:
        logging.info("client=%s message=%s", self.client_address[0], fmt % args)


def main() -> None:
    server = ThreadingHTTPServer((HOST, PORT), Handler)
    logging.info("Listening on %s:%s uid=%s gid=%s", HOST, PORT,
                 os.getuid() if hasattr(os, "getuid") else "n/a",
                 os.getgid() if hasattr(os, "getgid") else "n/a")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        logging.info("Shutdown requested")
    finally:
        server.server_close()


if __name__ == "__main__":
    main()

# Serveur HTTP local pour tester le build Web Godot.
# Ajoute les headers Cross-Origin nécessaires pour SharedArrayBuffer (threads).
#
# Usage : python serve_web.py
# Puis ouvre http://localhost:8000

import http.server
import socketserver
import os
import sys

PORT = 8000
DIRECTORY = os.path.join(os.path.dirname(os.path.abspath(__file__)), "dist", "web")


class CorsHTTPRequestHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=DIRECTORY, **kwargs)

    def end_headers(self):
        # Headers requis par Godot Web (thread_support=true)
        self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        self.send_header("Cross-Origin-Opener-Policy", "same-origin")
        self.send_header("Cross-Origin-Resource-Policy", "cross-origin")
        super().end_headers()


def main():
    if not os.path.isdir(DIRECTORY):
        print(f"Dossier introuvable : {DIRECTORY}")
        print("Lance d'abord l'export Web depuis Godot.")
        sys.exit(1)
    with socketserver.TCPServer(("", PORT), CorsHTTPRequestHandler) as httpd:
        print(f"Serveur Dan demarre : http://localhost:{PORT}")
        print(f"Sert depuis : {DIRECTORY}")
        print("CTRL+C pour stopper.")
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\nArret.")


if __name__ == "__main__":
    main()

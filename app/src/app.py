import os
from flask import Flask, jsonify, Response

app = Flask(__name__)
REQUEST_COUNT = 0


@app.route("/")
def index():
    global REQUEST_COUNT
    REQUEST_COUNT += 1
    return jsonify({
        "service": "prodpulse-api",
        "status": "ok",
        "environment": os.getenv("APP_ENV", "dev"),
    }), 200


@app.route("/healthz")
def healthz():
    return jsonify({"status": "healthy"}), 200


@app.route("/metrics")
def metrics():
    body = (
        "# HELP prodpulse_http_requests_total Total HTTP requests to index.\n"
        "# TYPE prodpulse_http_requests_total counter\n"
        f"prodpulse_http_requests_total {REQUEST_COUNT}\n"
    )
    return Response(body, mimetype="text/plain; version=0.0.4")


if __name__ == "__main__":
    port = int(os.getenv("PORT", "8080"))
    app.run(host="0.0.0.0", port=port)

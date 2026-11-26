# app/app.py – prosta aplikacja Flask do weryfikacji wdrożenia
import os
import socket
from datetime import datetime, timezone
 
from flask import Flask, jsonify
 
app = Flask(__name__)
APP_VERSION = "1.0.0"
 
 
@app.route("/")
def index():
    return jsonify(
        message="Laboratorium IaC – Technologie chmury obliczeniowej",
        version=APP_VERSION,
        environment=os.getenv("ENVIRONMENT", "unknown"),
        storage_account=os.getenv("STORAGE_ACCOUNT_NAME", "unknown"),
        host=socket.gethostname(),
        time_utc=datetime.now(timezone.utc).isoformat(),
    )
 
 
@app.route("/health")
def health():
    return jsonify(status="ok")

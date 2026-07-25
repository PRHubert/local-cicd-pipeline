from flask import Flask
import socket
import datetime

app = Flask(__name__)

@app.route("/")
def hello():
    return (
        f"<h1>This is the new greeting text to test Jenkins</h1>"
        f"<p>Hostname (container id): {socket.gethostname()}</p>"
        f"<p>Server time: {datetime.datetime.utcnow()} UTC</p>"
    )

@app.route("/health")
def health():
    return {"status": "ok"}, 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)

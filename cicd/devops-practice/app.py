from flask import Flask, jsonify
from datetime import datetime
import pytz

app = Flask(__name__)

def get_current_time():
    tz = pytz.timezone("Europe/Moscow")
    return datetime.now(tz).strftime("%Y-%m-%d %H:%M:%S")

@app.route("/time")
def get_time():
    return jsonify({"current_time": get_current_time()})

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
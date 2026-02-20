from flask import Flask
import os
import pymysql

app = Flask(__name__)


def db_ping():
    conn = pymysql.connect(
        host=os.environ.get("DB_HOST"),
        user=os.environ.get("DB_USER"),
        password=os.environ.get("DB_PASSWORD"),
        database=os.environ.get("DB_NAME"),
        connect_timeout=2,
    )
    with conn.cursor() as cur:
        cur.execute("SELECT 1")
        value = cur.fetchone()[0]
    conn.close()
    return value


@app.get("/")
def index():
    return {
        "service": "backend",
        "status": "ok",
        "db_ping": db_ping(),
    }

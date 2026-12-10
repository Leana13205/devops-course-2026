import os
from contextlib import closing

import psycopg2
from flask import Flask

app = Flask(__name__)


@app.get("/health")
def health():
    return "ok\n"


@app.get("/")
def index():
    with closing(psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"),
        dbname=os.getenv("POSTGRES_DB", "app"),
        user=os.getenv("POSTGRES_USER", "app"),
        password=os.getenv("POSTGRES_PASSWORD"),
        connect_timeout=3,
    )) as connection:
        with connection, connection.cursor() as cursor:
            cursor.execute(
                "CREATE TABLE IF NOT EXISTS visits "
                "(id SERIAL PRIMARY KEY, visited_at TIMESTAMPTZ DEFAULT now())"
            )
            cursor.execute("INSERT INTO visits DEFAULT VALUES")
            cursor.execute("SELECT COUNT(*) FROM visits")
            visits = cursor.fetchone()[0]
    return f"Hello from Docker, Lebedeva! Visits: {visits}\n"

import os
import pymysql
from flask import Flask, render_template, request, redirect, url_for, jsonify

app = Flask(__name__)

DB_CONFIG = {
    "host": os.environ.get("DB_HOST", "localhost"),
    "user": os.environ.get("DB_USER", "admin"),
    "password": os.environ.get("DB_PASSWORD", ""),
    "database": os.environ.get("DB_NAME", "notesdb"),
    "port": int(os.environ.get("DB_PORT", "3306")),
    "cursorclass": pymysql.cursors.DictCursor,
    "connect_timeout": 5,
    "autocommit": True,
}


def get_conn():
    return pymysql.connect(**DB_CONFIG)


def init_db():
    conn = get_conn()
    try:
        with conn.cursor() as cur:
            cur.execute(
                """
                CREATE TABLE IF NOT EXISTS notes (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    title VARCHAR(200) NOT NULL,
                    content TEXT,
                    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
                )
                """
            )
    finally:
        conn.close()


@app.route("/health")
def health():
    return jsonify(status="ok"), 200


@app.route("/health/db")
def health_db():
    try:
        conn = get_conn()
        with conn.cursor() as cur:
            cur.execute("SELECT 1")
        conn.close()
        return jsonify(status="ok", database="up"), 200
    except Exception:
        return jsonify(status="error", database="down"), 503


@app.route("/")
def index():
    try:
        init_db()
        conn = get_conn()
        with conn.cursor() as cur:
            cur.execute("SELECT id, title, content, created_at FROM notes ORDER BY id DESC")
            notes = cur.fetchall()
        conn.close()
        error = None
    except Exception:
        notes = []
        error = "Không kết nối được cơ sở dữ liệu"
    return render_template(
        "index.html",
        notes=notes,
        error=error,
        instance=os.environ.get("INSTANCE_ID", "local"),
    )


@app.route("/add", methods=["POST"])
def add():
    title = request.form.get("title", "").strip()[:200]
    content = request.form.get("content", "").strip()[:5000]
    if title:
        conn = get_conn()
        with conn.cursor() as cur:
            cur.execute("INSERT INTO notes (title, content) VALUES (%s, %s)", (title, content))
        conn.close()
    return redirect(url_for("index"))


@app.route("/delete/<int:note_id>", methods=["POST"])
def delete(note_id):
    conn = get_conn()
    with conn.cursor() as cur:
        cur.execute("DELETE FROM notes WHERE id = %s", (note_id,))
    conn.close()
    return redirect(url_for("index"))


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)

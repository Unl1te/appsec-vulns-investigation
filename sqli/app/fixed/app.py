from flask import Flask, request, render_template_string
import psycopg2, os

app = Flask(__name__)

def get_db():
    return psycopg2.connect(
        host=os.environ.get("DB_HOST", "db"),
        dbname=os.environ.get("DB_NAME", "appdb"),
        user=os.environ.get("DB_USER", "appuser"),
        password=os.environ.get("DB_PASSWORD", "apppass"),
    )

PAGE = """
<h2>User search</h2>
<form><input name="name" placeholder="username"><button>Search</button></form>
{% if rows is not none %}<h3>Results:</h3><ul>{% for r in rows %}<li>{{ r }}</li>{% endfor %}</ul>{% endif %}
"""

@app.route("/health")
def health():
    return "ok"

@app.route("/")
def index():
    name = request.args.get("name")
    rows = None
    if name is not None:
        conn = get_db(); cur = conn.cursor()
        # SECURE FIX: query and data are sent separately (parameterized query)
        cur.execute("SELECT username, email FROM users WHERE username = %s", (name,))
        rows = cur.fetchall()
        cur.close(); conn.close()
    return render_template_string(PAGE, rows=rows)

app.run(host="0.0.0.0", port=5000)

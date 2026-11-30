"""Library website (Flask). Every page runs one query of problem2_Queries.sql.

Run:  python app.py      then open http://127.0.0.1:5000
"""
import os
import re
import sys
from collections import OrderedDict

from flask import Flask, abort, render_template_string

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from dbtools import connect  # noqa: E402

QUERIES_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "problem2_Queries.sql")

TITLES = {
    "F2.1": "Above the average",
    "F2.2": "Never borrowed",
    "F2.3": "Best of the category",
    "F2.4": "Active members",
    "F2.5": "Reviews",
    "F2.6": "Countries and people",
}

app = Flask(__name__)


def load_queries(path=QUERIES_FILE):
    """Return {'F2.1': [(label, sql), ...], ...} read from the '-- F2.x' comments."""
    pages = OrderedDict()
    key = label = None
    buf = []

    def flush():
        sql = "\n".join(buf).strip().rstrip(";")
        if key and sql:
            pages.setdefault(key, []).append((label, sql))

    with open(path, encoding="utf-8") as f:
        for line in f:
            m = re.match(r"--\s*(F2\.\d)\s*(?:\(([a-z])\))?\s*(.*)", line.strip())
            if m:
                flush()
                buf = []
                key = m.group(1)
                label = (f"({m.group(2)}) " if m.group(2) else "") + m.group(3)
            elif key and not line.strip().startswith("--") and not line.strip().upper().startswith("USE "):
                buf.append(line.rstrip())
    flush()
    return pages


def run_query(sql):
    conn = connect("library")
    try:
        with conn.cursor() as cur:
            cur.execute(sql)
            return [d[0] for d in cur.description], cur.fetchall()
    finally:
        conn.close()


BASE = """<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Library - {{ title }}</title>
<style>
 body{font-family:system-ui,Arial,sans-serif;margin:0;background:#f5f6f8;color:#222}
 header{background:#1f3a5f;color:#fff;padding:14px 24px}
 header a{color:#fff;text-decoration:none;margin-right:16px}
 header a.on{border-bottom:2px solid #f0b429}
 main{max-width:960px;margin:24px auto;padding:0 16px}
 section{background:#fff;border-radius:8px;padding:16px 20px;margin-bottom:20px;box-shadow:0 1px 3px #0002}
 table{border-collapse:collapse;width:100%} th,td{text-align:left;padding:6px 10px;border-bottom:1px solid #e3e6ea}
 th{background:#eef1f5} code,pre{background:#f0f2f5;border-radius:4px}
 pre{padding:10px;overflow-x:auto;font-size:13px} .err{color:#b00020}
</style></head><body>
<header>{% for k, t in titles.items() %}<a href="/page/{{ k }}" class="{{ 'on' if k == current }}">{{ k }} {{ t }}</a>{% endfor %}</header>
<main>{{ body|safe }}</main></body></html>"""

INDEX = """<h1>Library</h1><p>Seven tables: author, publisher, category, book, member, loan, review.</p>
<ul>{% for k, t in titles.items() %}<li><a href="/page/{{ k }}"><b>{{ k }}</b> {{ t }}</a></li>{% endfor %}</ul>"""

PAGE = """<h1>{{ key }} {{ title }}</h1>
{% for s in sections %}<section><h3>{{ s.label }}</h3>
{% if s.error %}<p class="err">{{ s.error }}</p>{% else %}
<table><tr>{% for c in s.cols %}<th>{{ c }}</th>{% endfor %}</tr>
{% for r in s.rows %}<tr>{% for v in r %}<td>{{ '' if v is none else v }}</td>{% endfor %}</tr>
{% else %}<tr><td colspan="{{ s.cols|length }}">No rows</td></tr>{% endfor %}</table>{% endif %}
<details><summary>SQL</summary><pre>{{ s.sql }}</pre></details></section>{% endfor %}"""


def page(title, body_tpl, key=None, **ctx):
    body = render_template_string(body_tpl, titles=TITLES, title=title, **ctx)
    return render_template_string(BASE, title=title, body=body, titles=TITLES, current=key)


@app.route("/")
def index():
    return page("Home", INDEX)


@app.route("/page/<key>")
def show(key):
    queries = load_queries()
    if key not in queries:
        abort(404)
    sections = []
    for label, sql in queries[key]:
        s = {"label": label, "sql": sql}
        try:
            s["cols"], s["rows"] = run_query(sql)
        except Exception as e:  # show the database error on the page
            s["error"] = str(e)
        sections.append(s)
    return page(TITLES[key], PAGE, key=key, sections=sections)


if __name__ == "__main__":
    app.run(debug=True)

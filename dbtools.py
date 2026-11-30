"""Small helpers shared by setup_db.py, run_problem1.py and the website."""
import os
import pymysql
from pymysql.constants import CLIENT

CONFIG = dict(
    host=os.environ.get("DB_HOST", "localhost"),
    port=int(os.environ.get("DB_PORT", "3306")),
    user=os.environ.get("DB_USER", "root"),
    password=os.environ.get("DB_PASSWORD", ""),
)


def connect(database=None, **extra):
    return pymysql.connect(database=database, charset="utf8mb4", **CONFIG, **extra)


def run_script(path, database=None):
    """Run a whole .sql file (several statements), like: mysql -u root -p < file.sql"""
    with open(path, encoding="utf-8") as f:
        sql = f.read()
    conn = connect(database, client_flag=CLIENT.MULTI_STATEMENTS, autocommit=True)
    try:
        with conn.cursor() as cur:
            cur.execute(sql)
            while cur.nextset():
                pass
    finally:
        conn.close()

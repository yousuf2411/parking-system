import os
import re
import oracledb
from decimal import Decimal
from datetime import datetime, date
from dotenv import load_dotenv

load_dotenv(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '.env'))

DB_USER = os.getenv("DB_USER")
DB_PASS = os.getenv("DB_PASSWORD")
DB_DSN  = os.getenv("DB_DSN")


def get_connection():
    return oracledb.connect(user=DB_USER, password=DB_PASS, dsn=DB_DSN)


def load_sql(filename):
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'sql', filename)
    with open(path) as f:
        content = f.read()
    queries = {}
    parts = re.split(r'--\s*query:\s*(\w+)', content)
    for i in range(1, len(parts), 2):
        queries[parts[i].strip()] = parts[i + 1].strip()
    return queries


def _ser(v):
    if isinstance(v, Decimal):
        return float(v)
    if isinstance(v, (datetime, date)):
        return v.isoformat()
    return v


def to_dict(cursor, row):
    if row is None:
        return None
    return {d[0].lower(): _ser(v) for d, v in zip(cursor.description, row)}


def all_dicts(cursor):
    cols = [d[0].lower() for d in cursor.description]
    return [{col: _ser(v) for col, v in zip(cols, row)} for row in cursor.fetchall()]

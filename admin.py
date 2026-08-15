from fastapi import APIRouter
from datetime import datetime, timedelta
from db import get_connection, load_sql, to_dict, all_dicts

router = APIRouter()
q = load_sql("admin.sql")


def parse_range(start_date: str, end_date: str):
    start = datetime.strptime(start_date, "%Y-%m-%d")
    end   = datetime.strptime(end_date,   "%Y-%m-%d") + timedelta(days=1)
    return start, end


@router.get("/admin/dashboard-summary")
def dashboard_summary():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute(q["dashboard_summary"])
    result = to_dict(cur, cur.fetchone())
    cur.close(); conn.close()
    return result


@router.get("/admin/reports/usage")
def usage_report(startDate: str = "2026-01-01", endDate: str = "2026-12-31"):
    start, end = parse_range(startDate, endDate)
    conn = get_connection()
    cur = conn.cursor()
    cur.execute(q["usage_report"], {"start_date": start, "end_date": end})
    result = all_dicts(cur)
    cur.close(); conn.close()
    return result


@router.get("/admin/reports/revenue")
def revenue_report(startDate: str = "2026-01-01", endDate: str = "2026-12-31"):
    start, end = parse_range(startDate, endDate)
    conn = get_connection()
    cur = conn.cursor()
    cur.execute(q["revenue_report"], {"start_date": start, "end_date": end})
    result = all_dicts(cur)
    cur.close(); conn.close()
    return result


@router.get("/admin/logs")
def all_logs():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute(q["all_logs"])
    result = all_dicts(cur)
    cur.close(); conn.close()
    return result

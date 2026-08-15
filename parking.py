from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import Optional
from db import get_connection, load_sql, to_dict, all_dicts

router = APIRouter()
q = load_sql("parking.sql")


class UpdateStatusRequest(BaseModel):
    status: str


@router.get("/parking/lots")
def get_lots():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute(q["get_all_lots"])
    result = all_dicts(cur)
    cur.close(); conn.close()
    return result


@router.get("/parking/slots")
def get_slots(
    lotId:  Optional[int] = None,
    floor:  Optional[str] = None,
    status: Optional[str] = None,
):
    conn = get_connection()
    cur = conn.cursor()

    sql = q["get_all_slots"]
    conditions, params = [], {}

    if lotId is not None:
        conditions.append("s.lot_id = :lot_id")
        params["lot_id"] = lotId
    if floor:
        conditions.append("LOWER(s.floor_level) LIKE LOWER(:floor)")
        params["floor"] = f"%{floor}%"
    if status:
        conditions.append("LOWER(s.status) = LOWER(:status)")
        params["status"] = status

    if conditions:
        sql += " WHERE " + " AND ".join(conditions)
    sql += " ORDER BY s.slot_id"

    cur.execute(sql, params)
    result = all_dicts(cur)
    cur.close(); conn.close()
    return result


@router.put("/parking/slots/{slot_id}/status")
def update_slot_status(slot_id: int, req: UpdateStatusRequest):
    conn = get_connection()
    cur = conn.cursor()

    cur.execute(q["get_slot_by_id"], {"slot_id": slot_id})
    if not to_dict(cur, cur.fetchone()):
        raise HTTPException(404, "Slot not found")

    cur.execute(q["update_slot_status"], {"status": req.status, "slot_id": slot_id})
    conn.commit()
    cur.close(); conn.close()
    return {"message": "Slot status updated"}

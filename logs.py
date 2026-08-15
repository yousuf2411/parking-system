from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import Optional
from datetime import datetime
from db import get_connection, load_sql, to_dict

router = APIRouter()
q = load_sql("logs.sql")


class EntryRequest(BaseModel):
    vehicleNumber: str
    slotId: int
    bookingId: Optional[int] = None


class ExitRequest(BaseModel):
    logId: Optional[int] = None
    vehicleNumber: Optional[str] = None


@router.post("/logs/entry")
def record_entry(req: EntryRequest):
    conn = get_connection()
    cur = conn.cursor()
    now = datetime.now()

    if req.bookingId:
        cur.execute(q["find_booking_by_id"], {"booking_id": req.bookingId})
        booking = to_dict(cur, cur.fetchone())
        if not booking:
            raise HTTPException(404, "Booking not found")
        cur.execute(q["set_booking_active"], {"entry_time": now, "booking_id": req.bookingId})
        slot_id    = booking["slot_id"]
        booking_id = req.bookingId
    else:
        cur.execute(q["find_vehicle_by_number"], {"vehicle_number": req.vehicleNumber})
        vehicle = to_dict(cur, cur.fetchone())
        if not vehicle:
            raise HTTPException(404, "Vehicle not registered")

        cur.execute(q["get_next_booking_id"])
        booking_id = cur.fetchone()[0]
        cur.execute(q["insert_walkin_booking"], {
            "booking_id": booking_id,
            "user_id":    vehicle["user_id"],
            "vehicle_id": vehicle["vehicle_id"],
            "slot_id":    req.slotId,
            "entry_time": now,
        })
        slot_id = req.slotId

    cur.execute(q["set_slot_occupied"], {"slot_id": slot_id})
    conn.commit()
    cur.close(); conn.close()
    return {"message": "Entry recorded", "booking_id": booking_id, "entry_time": now.isoformat()}


@router.post("/logs/exit")
def record_exit(req: ExitRequest):
    conn = get_connection()
    cur = conn.cursor()
    now = datetime.now()

    booking_id = req.logId
    slot_id = None

    if not booking_id:
        if not req.vehicleNumber:
            raise HTTPException(400, "Provide logId or vehicleNumber")
        cur.execute(q["find_active_booking_by_vehicle"], {"vehicle_number": req.vehicleNumber})
        row = to_dict(cur, cur.fetchone())
        if not row:
            raise HTTPException(404, "No active booking found for this vehicle")
        booking_id = row["booking_id"]
        slot_id    = row["slot_id"]

    if not slot_id:
        cur.execute(q["find_booking_by_id"], {"booking_id": booking_id})
        booking = to_dict(cur, cur.fetchone())
        if not booking:
            raise HTTPException(404, "Booking not found")
        slot_id = booking["slot_id"]

    cur.execute(q["set_booking_completed"], {"exit_time": now, "booking_id": booking_id})
    cur.execute(q["set_slot_available"],    {"slot_id": slot_id})
    conn.commit()
    cur.close(); conn.close()
    return {"message": "Exit recorded", "booking_id": booking_id, "exit_time": now.isoformat()}

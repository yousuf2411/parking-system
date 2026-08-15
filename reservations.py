from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from datetime import datetime
from db import get_connection, load_sql, to_dict, all_dicts

router = APIRouter()
q = load_sql("reservations.sql")


class CreateReservationRequest(BaseModel):
    userId: int
    vehicleId: int
    slotId: int
    expectedEntryTime: str
    expectedExitTime: str


@router.post("/reservations")
def create_reservation(req: CreateReservationRequest):
    conn = get_connection()
    cur = conn.cursor()

    cur.execute(q["get_next_booking_id"])
    booking_id = cur.fetchone()[0]

    cur.execute(q["insert_booking"], {
        "booking_id": booking_id,
        "user_id":    req.userId,
        "vehicle_id": req.vehicleId,
        "slot_id":    req.slotId,
        "entry_time": datetime.fromisoformat(req.expectedEntryTime),
        "exit_time":  datetime.fromisoformat(req.expectedExitTime),
    })

    conn.commit()
    cur.close(); conn.close()
    return {"booking_id": booking_id, "message": "Reservation created"}


@router.get("/reservations/user/{user_id}")
def get_user_reservations(user_id: int):
    conn = get_connection()
    cur = conn.cursor()
    cur.execute(q["get_user_bookings"], {"user_id": user_id})
    result = all_dicts(cur)
    cur.close(); conn.close()
    return result


@router.put("/reservations/{booking_id}/cancel")
def cancel_reservation(booking_id: int):
    conn = get_connection()
    cur = conn.cursor()

    cur.execute(q["get_booking_by_id"], {"booking_id": booking_id})
    booking = to_dict(cur, cur.fetchone())
    if not booking:
        raise HTTPException(404, "Booking not found")

    cur.execute(q["cancel_booking"], {"booking_id": booking_id})
    cur.execute(q["free_slot"],      {"slot_id": booking["slot_id"]})

    conn.commit()
    cur.close(); conn.close()
    return {"message": "Booking cancelled"}

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import Optional
from datetime import datetime
from db import get_connection, load_sql, to_dict, all_dicts

router = APIRouter()
q = load_sql("billing.sql")


class PayRequest(BaseModel):
    bookingId: int
    amount: float
    paymentMethod: str


@router.get("/billing/calculate")
def calculate_fee(logId: Optional[int] = None, bookingId: Optional[int] = None):
    bid = logId or bookingId
    if not bid:
        raise HTTPException(400, "Provide logId or bookingId")

    conn = get_connection()
    cur = conn.cursor()
    cur.execute(q["calculate_fee"], {"booking_id": bid})
    result = to_dict(cur, cur.fetchone())
    cur.close(); conn.close()

    if not result:
        raise HTTPException(404, "Booking not found")
    return result


@router.post("/billing/pay")
def pay(req: PayRequest):
    conn = get_connection()
    cur = conn.cursor()

    cur.execute(q["get_next_payment_id"])
    payment_id = cur.fetchone()[0]
    cur.execute(q["insert_payment"], {
        "payment_id":     payment_id,
        "booking_id":     req.bookingId,
        "amount":         req.amount,
        "payment_method": req.paymentMethod,
        "payment_time":   datetime.now(),
    })

    conn.commit()
    cur.close(); conn.close()
    return {"payment_id": payment_id, "message": "Payment processed"}


@router.get("/billing/history/{user_id}")
def billing_history(user_id: int):
    conn = get_connection()
    cur = conn.cursor()
    cur.execute(q["get_billing_history"], {"user_id": user_id})
    result = all_dicts(cur)
    cur.close(); conn.close()
    return result

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import Optional
from db import get_connection, load_sql, to_dict, all_dicts

router = APIRouter()
q = load_sql("auth.sql")


class RegisterRequest(BaseModel):
    name: str
    email: str
    password: str
    phone: Optional[str] = None
    vehicle_number: Optional[str] = None
    vehicle_type: Optional[str] = None
    vehicle_model: Optional[str] = None


class LoginRequest(BaseModel):
    email: str
    password: str


class AddVehicleRequest(BaseModel):
    vehicle_number: str
    vehicle_type: Optional[str] = "Car"
    model: Optional[str] = ""


@router.post("/auth/register")
def register(req: RegisterRequest):
    conn = get_connection()
    cur = conn.cursor()

    cur.execute(q["get_user_by_email"], {"email": req.email})
    if cur.fetchone():
        raise HTTPException(400, "Email already registered")

    cur.execute(q["get_next_user_id"])
    user_id = cur.fetchone()[0]
    cur.execute(q["insert_user"], {
        "user_id": user_id, "name": req.name, "email": req.email,
        "phone": req.phone, "password": req.password, "user_type": "Registered"
    })

    if req.vehicle_number:
        cur.execute(q["get_next_vehicle_id"])
        vid = cur.fetchone()[0]
        cur.execute(q["insert_vehicle"], {
            "vehicle_id": vid, "user_id": user_id,
            "vehicle_number": req.vehicle_number,
            "vehicle_type": req.vehicle_type or "Car",
            "model": req.vehicle_model or ""
        })

    conn.commit()
    cur.close()
    conn.close()
    return {"user_id": user_id, "message": "Registered successfully"}


@router.post("/auth/login")
def login(req: LoginRequest):
    conn = get_connection()
    cur = conn.cursor()

    cur.execute(q["get_user_by_email_with_pass"], {"email": req.email})
    row = to_dict(cur, cur.fetchone())
    if row and row["password"] == req.password:
        cur.close(); conn.close()
        return {"token": f"user_{row['user_id']}", "user_id": row["user_id"], "role": "user"}

    cur.execute(q["get_admin_by_email_with_pass"], {"email": req.email})
    row = to_dict(cur, cur.fetchone())
    if row and row["password"] == req.password:
        cur.close(); conn.close()
        return {"token": f"admin_{row['admin_id']}", "admin_id": row["admin_id"], "role": row["role"]}

    cur.close(); conn.close()
    raise HTTPException(401, "Invalid credentials")


@router.get("/users/{user_id}")
def get_user(user_id: int):
    conn = get_connection()
    cur = conn.cursor()

    cur.execute(q["get_user_by_id"], {"user_id": user_id})
    user = to_dict(cur, cur.fetchone())
    if not user:
        raise HTTPException(404, "User not found")

    cur.execute(q["get_user_vehicles"], {"user_id": user_id})
    user["vehicles"] = all_dicts(cur)

    cur.close(); conn.close()
    return user


@router.post("/users/{user_id}/vehicles")
def add_vehicle(user_id: int, req: AddVehicleRequest):
    conn = get_connection()
    cur = conn.cursor()

    cur.execute(q["get_next_vehicle_id"])
    vid = cur.fetchone()[0]
    cur.execute(q["insert_vehicle"], {
        "vehicle_id": vid, "user_id": user_id,
        "vehicle_number": req.vehicle_number,
        "vehicle_type": req.vehicle_type,
        "model": req.model
    })

    conn.commit()
    cur.close(); conn.close()
    return {"vehicle_id": vid, "message": "Vehicle added"}

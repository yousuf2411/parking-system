from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from routers import auth, parking, reservations, logs, billing, admin

app = FastAPI(title="Smart Parking System API", version="1.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router,         prefix="/api")
app.include_router(parking.router,      prefix="/api")
app.include_router(reservations.router, prefix="/api")
app.include_router(logs.router,         prefix="/api")
app.include_router(billing.router,      prefix="/api")
app.include_router(admin.router,        prefix="/api")

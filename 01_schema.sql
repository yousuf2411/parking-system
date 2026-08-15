ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER SESSION SET CURRENT_SCHEMA = SYSTEM;
CREATE TABLE users (
    user_id NUMBER PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    email VARCHAR2(100) UNIQUE NOT NULL,
    phone VARCHAR2(20),
    password VARCHAR2(255) NOT NULL,
    user_type VARCHAR2(50)
);

CREATE TABLE admin (
    admin_id NUMBER PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    email VARCHAR2(100) UNIQUE NOT NULL,
    password VARCHAR2(255) NOT NULL,
    role VARCHAR2(50)
);

CREATE TABLE parking_lot (
    lot_id NUMBER PRIMARY KEY,
    name VARCHAR2(100),
    location VARCHAR2(255),
    total_slots NUMBER,
    available_slots NUMBER
);

CREATE TABLE vehicle (
    vehicle_id NUMBER PRIMARY KEY,
    user_id NUMBER,
    vehicle_number VARCHAR2(50) NOT NULL,
    vehicle_type VARCHAR2(50),
    model VARCHAR2(100),
    CONSTRAINT fk_vehicle_user FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE parking_slot (
    slot_id NUMBER PRIMARY KEY,
    lot_id NUMBER,
    slot_number VARCHAR2(50) NOT NULL,
    status VARCHAR2(50),
    floor_level VARCHAR2(50),
    CONSTRAINT fk_slot_lot FOREIGN KEY (lot_id) REFERENCES parking_lot(lot_id)
);

CREATE TABLE booking (
    booking_id NUMBER PRIMARY KEY,
    user_id NUMBER,
    vehicle_id NUMBER,
    slot_id NUMBER,
    entry_time TIMESTAMP,
    exit_time TIMESTAMP,
    booking_status VARCHAR2(50),
    CONSTRAINT fk_booking_user FOREIGN KEY (user_id) REFERENCES users(user_id),
    CONSTRAINT fk_booking_vehicle FOREIGN KEY (vehicle_id) REFERENCES vehicle(vehicle_id),
    CONSTRAINT fk_booking_slot FOREIGN KEY (slot_id) REFERENCES parking_slot(slot_id)
);

CREATE TABLE payment (
    payment_id NUMBER PRIMARY KEY,
    booking_id NUMBER,
    amount NUMBER(10, 2),
    payment_method VARCHAR2(50),
    payment_time TIMESTAMP,
    CONSTRAINT fk_payment_booking FOREIGN KEY (booking_id) REFERENCES booking(booking_id)
);
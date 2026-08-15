ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER SESSION SET CURRENT_SCHEMA = SYSTEM;
-- ==========================================
-- 1. ADMIN DATA
-- ==========================================
INSERT INTO admin (admin_id, name, email, password, role) VALUES (1, 'System Admin', 'admin@smartparking.com', 'hashed_pass_123', 'Superadmin');
INSERT INTO admin (admin_id, name, email, password, role) VALUES (2, 'John Manager', 'manager@smartparking.com', 'hashed_pass_456', 'Manager');
INSERT INTO admin (admin_id, name, email, password, role) VALUES (3, 'Support Team', 'support@smartparking.com', 'hashed_pass_789', 'Support');

-- ==========================================
-- 2. USER DATA
-- ==========================================
INSERT INTO users (user_id, name, email, phone, password, user_type) VALUES (1, 'Alice Johnson', 'alice.j@example.com', '+1-555-0101', 'pass123', 'Registered');
INSERT INTO users (user_id, name, email, phone, password, user_type) VALUES (2, 'Bob Smith', 'bob.smith@example.com', '+1-555-0102', 'pass123', 'Registered');
INSERT INTO users (user_id, name, email, phone, password, user_type) VALUES (3, 'Charlie Davis', 'charlie.d@example.com', '+1-555-0103', 'pass123', 'Registered');
INSERT INTO users (user_id, name, email, phone, password, user_type) VALUES (4, 'Diana Prince', 'diana.p@example.com', '+1-555-0104', 'pass123', 'Registered');
INSERT INTO users (user_id, name, email, phone, password, user_type) VALUES (5, 'Evan Wright', 'evan.w@example.com', '+1-555-0105', 'pass123', 'Registered');
INSERT INTO users (user_id, name, email, phone, password, user_type) VALUES (6, 'Fiona Gallagher', 'fiona.g@example.com', '+1-555-0106', 'pass123', 'Walk-in');
INSERT INTO users (user_id, name, email, phone, password, user_type) VALUES (7, 'George Miller', 'george.m@example.com', '+1-555-0107', 'pass123', 'Registered');
INSERT INTO users (user_id, name, email, phone, password, user_type) VALUES (8, 'Hannah Abbott', 'hannah.a@example.com', '+1-555-0108', 'pass123', 'Walk-in');

-- ==========================================
-- 3. PARKING LOT DATA
-- ==========================================
INSERT INTO parking_lot (lot_id, name, location, total_slots, available_slots) VALUES (1, 'Downtown Plaza Garage', '100 Main St, City Center', 50, 42);
INSERT INTO parking_lot (lot_id, name, location, total_slots, available_slots) VALUES (2, 'Northside Mall Parking', '450 North Blvd, Uptown', 120, 115);
INSERT INTO parking_lot (lot_id, name, location, total_slots, available_slots) VALUES (3, 'Airport Long-Term Lot', 'Terminal B, Int. Airport', 200, 195);

-- ==========================================
-- 4. VEHICLE DATA
-- ==========================================
-- Alice has two cars
INSERT INTO vehicle (vehicle_id, user_id, vehicle_number, vehicle_type, model) VALUES (1, 1, 'ABC-1234', 'Car', 'Toyota Camry');
INSERT INTO vehicle (vehicle_id, user_id, vehicle_number, vehicle_type, model) VALUES (2, 1, 'XYZ-9876', 'Car', 'Honda Civic');
-- Bob has a bike
INSERT INTO vehicle (vehicle_id, user_id, vehicle_number, vehicle_type, model) VALUES (3, 2, 'MOTO-55', 'Motorcycle', 'Yamaha R3');
-- Others
INSERT INTO vehicle (vehicle_id, user_id, vehicle_number, vehicle_type, model) VALUES (4, 3, 'DEF-5678', 'Car', 'Ford Focus');
INSERT INTO vehicle (vehicle_id, user_id, vehicle_number, vehicle_type, model) VALUES (5, 4, 'WONDER-1', 'Car', 'Tesla Model 3');
INSERT INTO vehicle (vehicle_id, user_id, vehicle_number, vehicle_type, model) VALUES (6, 5, 'LMN-3456', 'Car', 'Chevrolet Malibu');
INSERT INTO vehicle (vehicle_id, user_id, vehicle_number, vehicle_type, model) VALUES (7, 6, 'GHI-9012', 'Car', 'Nissan Altima');
INSERT INTO vehicle (vehicle_id, user_id, vehicle_number, vehicle_type, model) VALUES (8, 7, 'JKL-3456', 'Car', 'Hyundai Elantra');
INSERT INTO vehicle (vehicle_id, user_id, vehicle_number, vehicle_type, model) VALUES (9, 8, 'MNO-7890', 'Motorcycle', 'Kawasaki Ninja');

-- ==========================================
-- 5. PARKING SLOT DATA
-- ==========================================
-- Lot 1: Downtown Plaza (Floor 1)
INSERT INTO parking_slot (slot_id, lot_id, slot_number, status, floor_level) VALUES (1, 1, 'A-01', 'Available', 'Ground Floor');
INSERT INTO parking_slot (slot_id, lot_id, slot_number, status, floor_level) VALUES (2, 1, 'A-02', 'Occupied', 'Ground Floor');
INSERT INTO parking_slot (slot_id, lot_id, slot_number, status, floor_level) VALUES (3, 1, 'A-03', 'Available', 'Ground Floor');
INSERT INTO parking_slot (slot_id, lot_id, slot_number, status, floor_level) VALUES (4, 1, 'A-04', 'Occupied', 'Ground Floor');
INSERT INTO parking_slot (slot_id, lot_id, slot_number, status, floor_level) VALUES (5, 1, 'A-05', 'Maintenance', 'Ground Floor');
-- Lot 1: Downtown Plaza (Floor 2)
INSERT INTO parking_slot (slot_id, lot_id, slot_number, status, floor_level) VALUES (6, 1, 'B-01', 'Available', 'Level 2');
INSERT INTO parking_slot (slot_id, lot_id, slot_number, status, floor_level) VALUES (7, 1, 'B-02', 'Available', 'Level 2');
INSERT INTO parking_slot (slot_id, lot_id, slot_number, status, floor_level) VALUES (8, 1, 'B-03', 'Occupied', 'Level 2');

-- Lot 2: Northside Mall
INSERT INTO parking_slot (slot_id, lot_id, slot_number, status, floor_level) VALUES (9, 2, 'M-01', 'Available', 'Level 1');
INSERT INTO parking_slot (slot_id, lot_id, slot_number, status, floor_level) VALUES (10, 2, 'M-02', 'Occupied', 'Level 1');
INSERT INTO parking_slot (slot_id, lot_id, slot_number, status, floor_level) VALUES (11, 2, 'M-03', 'Available', 'Level 1');
INSERT INTO parking_slot (slot_id, lot_id, slot_number, status, floor_level) VALUES (12, 2, 'M-04', 'Available', 'Level 1');

-- Lot 3: Airport
INSERT INTO parking_slot (slot_id, lot_id, slot_number, status, floor_level) VALUES (13, 3, 'L-01', 'Occupied', 'Long Term Zone');
INSERT INTO parking_slot (slot_id, lot_id, slot_number, status, floor_level) VALUES (14, 3, 'L-02', 'Available', 'Long Term Zone');

-- ==========================================
-- 6. BOOKING DATA
-- ==========================================
-- Past Bookings (Completed)
INSERT INTO booking (booking_id, user_id, vehicle_id, slot_id, entry_time, exit_time, booking_status) 
VALUES (1, 1, 1, 1, TO_TIMESTAMP('2026-05-10 08:30:00', 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2026-05-10 12:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Completed');

INSERT INTO booking (booking_id, user_id, vehicle_id, slot_id, entry_time, exit_time, booking_status) 
VALUES (2, 2, 3, 9, TO_TIMESTAMP('2026-05-12 14:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2026-05-12 15:45:00', 'YYYY-MM-DD HH24:MI:SS'), 'Completed');

INSERT INTO booking (booking_id, user_id, vehicle_id, slot_id, entry_time, exit_time, booking_status) 
VALUES (3, 3, 4, 3, TO_TIMESTAMP('2026-05-13 09:15:00', 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2026-05-13 18:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Completed');

-- Active Bookings (Currently parked - exit time is null or in the future)
INSERT INTO booking (booking_id, user_id, vehicle_id, slot_id, entry_time, exit_time, booking_status) 
VALUES (4, 4, 5, 2, TO_TIMESTAMP('2026-05-15 08:00:00', 'YYYY-MM-DD HH24:MI:SS'), NULL, 'Active');

INSERT INTO booking (booking_id, user_id, vehicle_id, slot_id, entry_time, exit_time, booking_status) 
VALUES (5, 5, 6, 4, TO_TIMESTAMP('2026-05-15 10:30:00', 'YYYY-MM-DD HH24:MI:SS'), NULL, 'Active');

INSERT INTO booking (booking_id, user_id, vehicle_id, slot_id, entry_time, exit_time, booking_status) 
VALUES (6, 6, 7, 8, TO_TIMESTAMP('2026-05-15 11:45:00', 'YYYY-MM-DD HH24:MI:SS'), NULL, 'Active');

INSERT INTO booking (booking_id, user_id, vehicle_id, slot_id, entry_time, exit_time, booking_status) 
VALUES (7, 7, 8, 10, TO_TIMESTAMP('2026-05-15 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), NULL, 'Active');

INSERT INTO booking (booking_id, user_id, vehicle_id, slot_id, entry_time, exit_time, booking_status) 
VALUES (8, 8, 9, 13, TO_TIMESTAMP('2026-05-14 06:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2026-05-20 18:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Active');

-- Cancelled Bookings
INSERT INTO booking (booking_id, user_id, vehicle_id, slot_id, entry_time, exit_time, booking_status) 
VALUES (9, 1, 2, 6, TO_TIMESTAMP('2026-05-16 10:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2026-05-16 12:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Cancelled');


-- ==========================================
-- 7. PAYMENT DATA
-- ==========================================
-- Payments for completed bookings
INSERT INTO payment (payment_id, booking_id, amount, payment_method, payment_time) 
VALUES (1, 1, 15.00, 'Credit Card', TO_TIMESTAMP('2026-05-10 12:35:00', 'YYYY-MM-DD HH24:MI:SS'));

INSERT INTO payment (payment_id, booking_id, amount, payment_method, payment_time) 
VALUES (2, 2, 5.50, 'Mobile Wallet', TO_TIMESTAMP('2026-05-12 15:50:00', 'YYYY-MM-DD HH24:MI:SS'));

INSERT INTO payment (payment_id, booking_id, amount, payment_method, payment_time) 
VALUES (3, 3, 25.00, 'Debit Card', TO_TIMESTAMP('2026-05-13 18:05:00', 'YYYY-MM-DD HH24:MI:SS'));

-- Pre-payments / Advances for Active bookings
INSERT INTO payment (payment_id, booking_id, amount, payment_method, payment_time) 
VALUES (4, 4, 10.00, 'Credit Card', TO_TIMESTAMP('2026-05-15 08:05:00', 'YYYY-MM-DD HH24:MI:SS'));

INSERT INTO payment (payment_id, booking_id, amount, payment_method, payment_time) 
VALUES (5, 8, 120.00, 'Credit Card', TO_TIMESTAMP('2026-05-14 05:45:00', 'YYYY-MM-DD HH24:MI:SS'));

COMMIT;
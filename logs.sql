-- query: find_vehicle_by_number
SELECT vehicle_id, user_id FROM vehicle WHERE vehicle_number = :vehicle_number

-- query: find_active_booking_by_vehicle
SELECT b.booking_id, b.slot_id FROM booking b
JOIN vehicle v ON b.vehicle_id = v.vehicle_id
WHERE v.vehicle_number = :vehicle_number
  AND b.booking_status IN ('Active', 'Pending')
  AND ROWNUM = 1

-- query: get_next_booking_id
SELECT NVL(MAX(booking_id), 0) + 1 FROM booking

-- query: insert_walkin_booking
INSERT INTO booking (booking_id, user_id, vehicle_id, slot_id, entry_time, exit_time, booking_status)
VALUES (:booking_id, :user_id, :vehicle_id, :slot_id, :entry_time, NULL, 'Active')

-- query: set_booking_active
UPDATE booking SET entry_time = :entry_time, booking_status = 'Active' WHERE booking_id = :booking_id

-- query: set_slot_occupied
UPDATE parking_slot SET status = 'Occupied' WHERE slot_id = :slot_id

-- query: find_booking_by_id
SELECT booking_id, slot_id, user_id, vehicle_id FROM booking WHERE booking_id = :booking_id

-- query: set_booking_completed
UPDATE booking SET exit_time = :exit_time, booking_status = 'Completed' WHERE booking_id = :booking_id

-- query: set_slot_available
UPDATE parking_slot SET status = 'Available' WHERE slot_id = :slot_id

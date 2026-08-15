-- query: get_next_booking_id
SELECT NVL(MAX(booking_id), 0) + 1 FROM booking

-- query: insert_booking
INSERT INTO booking (booking_id, user_id, vehicle_id, slot_id, entry_time, exit_time, booking_status)
VALUES (:booking_id, :user_id, :vehicle_id, :slot_id, :entry_time, :exit_time, 'Pending')

-- query: get_user_bookings
SELECT b.booking_id, b.user_id, b.vehicle_id, b.slot_id,
       b.entry_time, b.exit_time, b.booking_status,
       v.vehicle_number, s.slot_number, l.name AS lot_name
FROM booking b
JOIN vehicle v ON b.vehicle_id = v.vehicle_id
JOIN parking_slot s ON b.slot_id = s.slot_id
JOIN parking_lot l ON s.lot_id = l.lot_id
WHERE b.user_id = :user_id
ORDER BY b.booking_id DESC

-- query: get_booking_by_id
SELECT booking_id, user_id, vehicle_id, slot_id, entry_time, exit_time, booking_status
FROM booking WHERE booking_id = :booking_id

-- query: cancel_booking
UPDATE booking SET booking_status = 'Cancelled' WHERE booking_id = :booking_id

-- query: free_slot
UPDATE parking_slot SET status = 'Available' WHERE slot_id = :slot_id

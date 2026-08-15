-- query: calculate_fee
SELECT b.booking_id, b.entry_time, b.exit_time,
       ROUND((CAST(NVL(b.exit_time, SYSTIMESTAMP) AS DATE) - CAST(b.entry_time AS DATE)) * 24, 2) AS hours,
       CEIL((CAST(NVL(b.exit_time, SYSTIMESTAMP) AS DATE) - CAST(b.entry_time AS DATE)) * 24) * 2.00 AS amount
FROM booking b
WHERE b.booking_id = :booking_id

-- query: get_next_payment_id
SELECT NVL(MAX(payment_id), 0) + 1 FROM payment

-- query: insert_payment
INSERT INTO payment (payment_id, booking_id, amount, payment_method, payment_time)
VALUES (:payment_id, :booking_id, :amount, :payment_method, :payment_time)

-- query: get_billing_history
SELECT p.payment_id, p.booking_id, p.amount, p.payment_method, p.payment_time,
       b.entry_time, b.exit_time, v.vehicle_number, s.slot_number, l.name AS lot_name
FROM payment p
JOIN booking b ON p.booking_id = b.booking_id
JOIN vehicle v ON b.vehicle_id = v.vehicle_id
JOIN parking_slot s ON b.slot_id = s.slot_id
JOIN parking_lot l ON s.lot_id = l.lot_id
WHERE b.user_id = :user_id
ORDER BY p.payment_time DESC

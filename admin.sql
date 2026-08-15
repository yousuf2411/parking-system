-- query: dashboard_summary
SELECT
  (SELECT COUNT(*) FROM parking_slot WHERE status = 'Available')  AS available_slots,
  (SELECT COUNT(*) FROM parking_slot WHERE status = 'Occupied')   AS occupied_slots,
  (SELECT COUNT(*) FROM booking WHERE booking_status = 'Active')  AS active_reservations,
  (SELECT NVL(SUM(amount), 0) FROM payment
   WHERE TRUNC(payment_time) = TRUNC(SYSDATE))                    AS today_revenue
FROM DUAL

-- query: usage_report
SELECT pl.name AS lot_name, s.floor_level,
       COUNT(b.booking_id) AS total_bookings,
       ROUND(AVG((CAST(NVL(b.exit_time, SYSTIMESTAMP) AS DATE) - CAST(b.entry_time AS DATE)) * 24), 2) AS avg_hours
FROM booking b
JOIN parking_slot s  ON b.slot_id = s.slot_id
JOIN parking_lot pl  ON s.lot_id  = pl.lot_id
WHERE b.entry_time BETWEEN :start_date AND :end_date
GROUP BY pl.name, s.floor_level
ORDER BY total_bookings DESC

-- query: revenue_report
SELECT TRUNC(payment_time) AS payment_date,
       COUNT(*)             AS total_transactions,
       SUM(amount)          AS total_revenue,
       ROUND(AVG(amount), 2) AS avg_amount
FROM payment
WHERE payment_time BETWEEN :start_date AND :end_date
GROUP BY TRUNC(payment_time)
ORDER BY payment_date DESC

-- query: all_logs
SELECT b.booking_id, u.name AS user_name, v.vehicle_number,
       pl.name AS lot_name, s.slot_number,
       b.entry_time, b.exit_time, b.booking_status
FROM booking b
JOIN users u        ON b.user_id    = u.user_id
JOIN vehicle v      ON b.vehicle_id = v.vehicle_id
JOIN parking_slot s ON b.slot_id    = s.slot_id
JOIN parking_lot pl ON s.lot_id     = pl.lot_id
ORDER BY b.booking_id DESC

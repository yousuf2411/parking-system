-- query: get_all_lots
SELECT lot_id, name, location, total_slots, available_slots
FROM parking_lot ORDER BY lot_id

-- query: get_all_slots
SELECT s.slot_id, s.lot_id, s.slot_number, s.status, s.floor_level, l.name AS lot_name
FROM parking_slot s
JOIN parking_lot l ON s.lot_id = l.lot_id

-- query: get_slot_by_id
SELECT slot_id, lot_id, slot_number, status, floor_level
FROM parking_slot WHERE slot_id = :slot_id

-- query: update_slot_status
UPDATE parking_slot SET status = :status WHERE slot_id = :slot_id

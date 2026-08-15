-- query: get_user_by_email
SELECT user_id, name, email, phone, user_type FROM users WHERE email = :email

-- query: get_user_by_email_with_pass
SELECT user_id, name, email, phone, password, user_type FROM users WHERE email = :email

-- query: get_admin_by_email_with_pass
SELECT admin_id, name, email, password, role FROM admin WHERE email = :email

-- query: get_user_by_id
SELECT user_id, name, email, phone, user_type FROM users WHERE user_id = :user_id

-- query: get_user_vehicles
SELECT vehicle_id, user_id, vehicle_number, vehicle_type, model
FROM vehicle WHERE user_id = :user_id ORDER BY vehicle_id

-- query: get_next_user_id
SELECT NVL(MAX(user_id), 0) + 1 FROM users

-- query: insert_user
INSERT INTO users (user_id, name, email, phone, password, user_type)
VALUES (:user_id, :name, :email, :phone, :password, :user_type)

-- query: get_next_vehicle_id
SELECT NVL(MAX(vehicle_id), 0) + 1 FROM vehicle

-- query: insert_vehicle
INSERT INTO vehicle (vehicle_id, user_id, vehicle_number, vehicle_type, model)
VALUES (:vehicle_id, :user_id, :vehicle_number, :vehicle_type, :model)

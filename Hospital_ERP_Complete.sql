
CREATE DATABASE IF NOT EXISTS hospital_erp;
USE hospital_erp;

CREATE TABLE departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    location VARCHAR(100)
);

CREATE TABLE doctors (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(100),
    phone VARCHAR(15) UNIQUE,
    department_id INT NOT NULL,
    FOREIGN KEY (department_id)
        REFERENCES departments(department_id)
);

CREATE TABLE patients (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_name VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    gender VARCHAR(10),
    phone VARCHAR(15) UNIQUE,
    address VARCHAR(255)
);


CREATE TABLE appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATETIME NOT NULL,
    reason VARCHAR(255),
    status VARCHAR(20) DEFAULT 'Scheduled',
    FOREIGN KEY (patient_id)
        REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id)
        REFERENCES doctors(doctor_id)
);

CREATE TABLE medical_records (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT NOT NULL,
    diagnosis VARCHAR(255) NOT NULL,
    treatment TEXT,
    prescription TEXT,
    record_date DATE NOT NULL,
    FOREIGN KEY (appointment_id)
        REFERENCES appointments(appointment_id)
);

CREATE TABLE bills (
    bill_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT NOT NULL UNIQUE,
    bill_date DATE NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    bill_status VARCHAR(20) DEFAULT 'Pending',
    FOREIGN KEY (appointment_id)
        REFERENCES appointments(appointment_id),
    CHECK (total_amount >= 0)
);

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    bill_id INT NOT NULL,
    payment_date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(30),
    FOREIGN KEY (bill_id)
        REFERENCES bills(bill_id),
    CHECK (amount > 0)
);

SHOW TABLES;

-- 1. Departments
INSERT INTO departments (department_name, location) VALUES
('Cardiology', 'Block A'),
('Neurology', 'Block B'),
('Orthopedics', 'Block C'),
('General Medicine', 'Block D');

-- 2. Doctors
INSERT INTO doctors
(doctor_name, specialization, phone, department_id) VALUES
('Dr. Arun Kumar', 'Cardiologist', '9876500001', 1),
('Dr. Priya Sharma', 'Neurologist', '9876500002', 2),
('Dr. Rajesh', 'Orthopedic Surgeon', '9876500003', 3),
('Dr. Meena', 'General Physician', '9876500004', 4);

-- 3. Patients
INSERT INTO patients
(patient_name, date_of_birth, gender, phone, address) VALUES
('Vijay', '2002-05-12', 'Male', '9000000001', 'Puducherry'),
('Anitha', '1998-08-20', 'Female', '9000000002', 'Chennai'),
('Karthik', '2000-02-15', 'Male', '9000000003', 'Cuddalore'),
('Divya', '1995-11-25', 'Female', '9000000004', 'Villupuram'),
('Rahul', '2001-06-10', 'Male', '9000000005', 'Puducherry');

-- 4. Appointments
INSERT INTO appointments
(patient_id, doctor_id, appointment_date, reason, status) VALUES
(1, 1, '2026-12-10 10:00:00', 'Chest discomfort', 'Completed'),
(2, 2, '2026-12-10 11:00:00', 'Headache', 'Completed'),
(3, 3, '2026-12-11 09:30:00', 'Knee pain', 'Completed'),
(4, 4, '2026-12-11 12:00:00', 'Fever', 'Scheduled'),
(5, 1, '2026-12-12 10:30:00', 'Regular checkup', 'Completed');

-- 5. Medical Records
INSERT INTO medical_records
(appointment_id, diagnosis, treatment, prescription, record_date) VALUES
(1, 'Mild hypertension', 'Lifestyle changes and monitoring', 'Prescribed medication', '2026-12-10'),
(2, 'Migraine', 'Rest and follow-up', 'Migraine medication', '2026-12-10'),
(3, 'Joint inflammation', 'Physiotherapy', 'Pain relief medication', '2026-12-11'),
(5, 'Normal checkup', 'Routine health monitoring', 'No medication', '2026-12-12');

-- 6. Bills
INSERT INTO bills
(appointment_id, bill_date, total_amount, bill_status) VALUES
(1, '2026-12-10', 1500.00, 'Paid'),
(2, '2026-12-10', 2000.00, 'Paid'),
(3, '2026-12-11', 2500.00, 'Pending'),
(4, '2026-12-11', 500.00, 'Pending'),
(5, '2026-12-12', 1000.00, 'Paid');

-- 7. Payments
INSERT INTO payments
(bill_id, payment_date, amount, payment_method) VALUES
(1, '2026-12-10', 1500.00, 'UPI'),
(2, '2026-12-10', 2000.00, 'Cash'),
(3, '2026-12-11', 1000.00, 'Card'),
(5, '2026-12-12', 1000.00, 'UPI');

SELECT * FROM departments;
SELECT * FROM doctors;
SELECT * FROM patients;
SELECT * FROM appointments;
SELECT * FROM medical_records;
SELECT * FROM bills;
SELECT * FROM payments;

-- View 1: Complete appointment details
CREATE OR REPLACE VIEW appointment_details AS
SELECT
    a.appointment_id,
    p.patient_name,
    d.doctor_name,
    dep.department_name,
    a.appointment_date,
    a.reason,
    a.status
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id
JOIN departments dep ON d.department_id = dep.department_id;

-- View 2: Patient billing details
CREATE OR REPLACE VIEW patient_billing AS
SELECT
    b.bill_id,
    p.patient_name,
    b.bill_date,
    b.total_amount,
    b.bill_status
FROM bills b
JOIN appointments a ON b.appointment_id = a.appointment_id
JOIN patients p ON a.patient_id = p.patient_id;

-- View 3: Doctor appointment summary
CREATE OR REPLACE VIEW doctor_appointment_summary AS
SELECT
    d.doctor_id,
    d.doctor_name,
    COUNT(a.appointment_id) AS total_appointments
FROM doctors d
LEFT JOIN appointments a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.doctor_name;


SELECT * FROM appointment_details;
SELECT * FROM patient_billing;
SELECT * FROM doctor_appointment_summary;


CREATE INDEX idx_patient_name
ON patients(patient_name);

CREATE INDEX idx_doctor_name
ON doctors(doctor_name);

CREATE INDEX idx_appointment_date
ON appointments(appointment_date);

CREATE INDEX idx_appointment_status
ON appointments(status);

CREATE INDEX idx_bill_status
ON bills(bill_status);


-- Test 1: Check total patient records
SELECT COUNT(*) AS total_patients FROM patients;

-- Test 2: Check total doctors
SELECT COUNT(*) AS total_doctors FROM doctors;

-- Test 3: Check appointments
SELECT COUNT(*) AS total_appointments FROM appointments;

-- Test 4: Check duplicate patient phone numbers
SELECT phone, COUNT(*)
FROM patients
GROUP BY phone
HAVING COUNT(*) > 1;

-- Test 5: Check appointments without valid patients
SELECT a.*
FROM appointments a
LEFT JOIN patients p ON a.patient_id = p.patient_id
WHERE p.patient_id IS NULL;

-- Test 6: Check total payments for each bill
SELECT
    b.bill_id,
    b.total_amount,
    COALESCE(SUM(p.amount), 0) AS amount_paid
FROM bills b
LEFT JOIN payments p ON b.bill_id = p.bill_id
GROUP BY b.bill_id, b.total_amount;

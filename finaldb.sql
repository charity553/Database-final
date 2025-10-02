-- CREATE DATABASE and tables for Clinic Booking System

DROP DATABASE IF EXISTS clinic_booking;
CREATE DATABASE clinic_booking
USE clinic_booking;

-- -----------------------------------------------------
-- Table: patients
-- Stores patient contact and basic info
-- -----------------------------------------------------
CREATE TABLE patients (
  id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name  VARCHAR(100) NOT NULL,
  date_of_birth DATE NULL,
  email VARCHAR(255) NULL,
  phone VARCHAR(30) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_patients_email UNIQUE (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------
-- Table: doctors
-- Stores doctor profile and specialty
-- -----------------------------------------------------
CREATE TABLE doctors (
  id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name  VARCHAR(100) NOT NULL,
  email VARCHAR(255) NULL,
  phone VARCHAR(30) NULL,
  specialty VARCHAR(150) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_doctors_email UNIQUE (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- Table: rooms
-- clinic rooms where appointments can occur

CREATE TABLE rooms (
  id INT AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(50) NOT NULL, -- e.g., "R-101"
  name VARCHAR(150) NULL,
  location VARCHAR(255) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT uq_rooms_code UNIQUE (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- Table: appointments
-- Each appointment links a patient and a doctor
-- Includes appointment_datetime and status.
-- Unique constraints prevent double-booking a doctor or a room at the same datetime.

CREATE TABLE appointments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id INT NOT NULL,
  doctor_id  INT NOT NULL,
  room_id    INT NULL,
  appointment_datetime DATETIME NOT NULL,
  duration_minutes INT NOT NULL DEFAULT 30,
  reason TEXT NULL,
  status ENUM('scheduled','checked_in','completed','cancelled','no_show') NOT NULL DEFAULT 'scheduled',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  -- Foreign keys
  CONSTRAINT fk_appointments_patient FOREIGN KEY (patient_id)
    REFERENCES patients(id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_appointments_doctor FOREIGN KEY (doctor_id)
    REFERENCES doctors(id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_appointments_room FOREIGN KEY (room_id)
    REFERENCES rooms(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Prevent scheduling two appointments for the same doctor at the exact same datetime
CREATE UNIQUE INDEX ux_doctor_datetime ON appointments (doctor_id, appointment_datetime);

-- Optionally prevent scheduling the same room at the same time
CREATE UNIQUE INDEX ux_room_datetime ON appointments (room_id, appointment_datetime);

-- Table: appointment_notes
-- One-to-many: an appointment can have multiple notes
CREATE TABLE appointment_notes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  appointment_id INT NOT NULL,
  note_text TEXT NOT NULL,
  author VARCHAR(150) NULL, 
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_notes_appointment FOREIGN KEY (appointment_id)
    REFERENCES appointments(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- Table: prescriptions 
CREATE TABLE prescriptions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  appointment_id INT NOT NULL,
  medication VARCHAR(250) NOT NULL,
  dose VARCHAR(100) NULL,
  instructions TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_presc_appointment FOREIGN KEY (appointment_id)
    REFERENCES appointments(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- insert sample data
INSERT INTO patients (first_name, last_name, date_of_birth, email, phone)
VALUES
('John','Doe','1990-01-05','john.doe@example.com','+254700000001'),
('Jane','Smith','1985-06-10','jane.smith@example.com','+254700000002');

INSERT INTO doctors (first_name, last_name, specialty, email)
VALUES
('Alice','Ngugi','General Practitioner','alice.ngugi@clinic.local'),
('David','Otieno','Pediatrics','david.otieno@clinic.local');

INSERT INTO rooms (code, name) VALUES ('R-101','Consult Room 1'), ('R-102','Consult Room 2');

INSERT INTO appointments (patient_id, doctor_id, room_id, appointment_datetime, duration_minutes, reason)
VALUES
(1, 1, 1, '2025-10-10 09:00:00', 30, 'Routine checkup'),
(2, 2, 2, '2025-10-10 10:00:00', 45, 'Child fever');

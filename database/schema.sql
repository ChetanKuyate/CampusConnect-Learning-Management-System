-- CampusConnect MVP - MySQL 8.0+ schema
-- Source: finalized CampusConnect MVP database design.
-- Run this once against a new database. It never drops existing data.

CREATE DATABASE IF NOT EXISTS campusconnect
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE campusconnect;

CREATE TABLE IF NOT EXISTS role (
  role_id INT AUTO_INCREMENT PRIMARY KEY,
  role_name VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- `user` is avoided as a table name because it can be confused with MySQL's
-- USER() function. The application will map its User entity to `users`.
CREATE TABLE IF NOT EXISTS users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(120) NOT NULL UNIQUE,
  username VARCHAR(50) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  role_id INT NOT NULL,
  first_name VARCHAR(50) NOT NULL,
  last_name VARCHAR(50) NOT NULL,
  phone VARCHAR(20) NULL,
  address VARCHAR(255) NULL,
  dob DATE NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_users_role
    FOREIGN KEY (role_id) REFERENCES role(role_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS branch (
  branch_id INT AUTO_INCREMENT PRIMARY KEY,
  branch_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS semester (
  sem_id INT AUTO_INCREMENT PRIMARY KEY,
  sem_name VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS subject (
  subject_id INT AUTO_INCREMENT PRIMARY KEY,
  subject_name VARCHAR(150) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS student (
  student_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL UNIQUE,
  branch_id INT NOT NULL,
  roll_no VARCHAR(30) NOT NULL UNIQUE,
  admission_year YEAR NOT NULL,
  CONSTRAINT fk_student_user
    FOREIGN KEY (user_id) REFERENCES users(user_id),
  CONSTRAINT fk_student_branch
    FOREIGN KEY (branch_id) REFERENCES branch(branch_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS faculty (
  faculty_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL UNIQUE,
  branch_id INT NOT NULL,
  doj DATE NULL,
  designation VARCHAR(100) NULL,
  experience DECIMAL(4,1) NULL,
  specialization VARCHAR(150) NULL,
  degree VARCHAR(100) NULL,
  CONSTRAINT fk_faculty_user
    FOREIGN KEY (user_id) REFERENCES users(user_id),
  CONSTRAINT fk_faculty_branch
    FOREIGN KEY (branch_id) REFERENCES branch(branch_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS student_semester (
  id INT AUTO_INCREMENT PRIMARY KEY,
  student_id INT NOT NULL,
  sem_id INT NOT NULL,
  academic_year VARCHAR(9) NOT NULL,
  CONSTRAINT uq_student_semester UNIQUE (student_id, sem_id, academic_year),
  CONSTRAINT fk_student_semester_student
    FOREIGN KEY (student_id) REFERENCES student(student_id),
  CONSTRAINT fk_student_semester_semester
    FOREIGN KEY (sem_id) REFERENCES semester(sem_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS branch_subject (
  branch_sub_id INT AUTO_INCREMENT PRIMARY KEY,
  branch_id INT NOT NULL,
  sem_id INT NOT NULL,
  subject_id INT NOT NULL,
  CONSTRAINT uq_branch_subject UNIQUE (branch_id, sem_id, subject_id),
  CONSTRAINT fk_branch_subject_branch
    FOREIGN KEY (branch_id) REFERENCES branch(branch_id),
  CONSTRAINT fk_branch_subject_semester
    FOREIGN KEY (sem_id) REFERENCES semester(sem_id),
  CONSTRAINT fk_branch_subject_subject
    FOREIGN KEY (subject_id) REFERENCES subject(subject_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS faculty_subject (
  id INT AUTO_INCREMENT PRIMARY KEY,
  faculty_id INT NOT NULL,
  branch_sub_id INT NOT NULL,
  CONSTRAINT uq_faculty_subject UNIQUE (faculty_id, branch_sub_id),
  CONSTRAINT fk_faculty_subject_faculty
    FOREIGN KEY (faculty_id) REFERENCES faculty(faculty_id),
  CONSTRAINT fk_faculty_subject_branch_subject
    FOREIGN KEY (branch_sub_id) REFERENCES branch_subject(branch_sub_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS notes (
  note_id INT AUTO_INCREMENT PRIMARY KEY,
  faculty_id INT NOT NULL,
  branch_sub_id INT NOT NULL,
  title VARCHAR(200) NOT NULL,
  file_url VARCHAR(500) NOT NULL,
  uploaded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_notes_faculty
    FOREIGN KEY (faculty_id) REFERENCES faculty(faculty_id),
  CONSTRAINT fk_notes_branch_subject
    FOREIGN KEY (branch_sub_id) REFERENCES branch_subject(branch_sub_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS assignment (
  assignment_id INT AUTO_INCREMENT PRIMARY KEY,
  branch_sub_id INT NOT NULL,
  faculty_id INT NOT NULL,
  title VARCHAR(200) NOT NULL,
  description TEXT NULL,
  file_url VARCHAR(500) NULL,
  date_given DATE NOT NULL,
  due_date DATETIME NOT NULL,
  CONSTRAINT fk_assignment_branch_subject
    FOREIGN KEY (branch_sub_id) REFERENCES branch_subject(branch_sub_id),
  CONSTRAINT fk_assignment_faculty
    FOREIGN KEY (faculty_id) REFERENCES faculty(faculty_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS assignment_submission (
  submission_id INT AUTO_INCREMENT PRIMARY KEY,
  assignment_id INT NOT NULL,
  student_id INT NOT NULL,
  file_url VARCHAR(500) NOT NULL,
  submitted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status VARCHAR(20) NOT NULL DEFAULT 'SUBMITTED',
  CONSTRAINT uq_assignment_submission UNIQUE (assignment_id, student_id),
  CONSTRAINT fk_assignment_submission_assignment
    FOREIGN KEY (assignment_id) REFERENCES assignment(assignment_id),
  CONSTRAINT fk_assignment_submission_student
    FOREIGN KEY (student_id) REFERENCES student(student_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS notice (
  notice_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  title VARCHAR(200) NOT NULL,
  content TEXT NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  expiry_date DATETIME NULL,
  CONSTRAINT fk_notice_user
    FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB;

-- Indexes for common list/filter queries. (UNIQUE constraints already create
-- indexes for the referenced combinations.)
CREATE INDEX idx_users_role_id ON users(role_id);
CREATE INDEX idx_student_branch_id ON student(branch_id);
CREATE INDEX idx_faculty_branch_id ON faculty(branch_id);
CREATE INDEX idx_notes_branch_subject_uploaded ON notes(branch_sub_id, uploaded_at);
CREATE INDEX idx_assignment_branch_subject_due ON assignment(branch_sub_id, due_date);
CREATE INDEX idx_notice_created_expiry ON notice(created_at, expiry_date);

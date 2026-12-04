-- =====================================================================
-- Student Performance & Attendance Tracker  (MySQL 8.0+)
-- =====================================================================

DROP DATABASE IF EXISTS student_tracker;
CREATE DATABASE student_tracker;
USE student_tracker;

-- =====================================================================
-- 1. SCHEMA (Primary & Foreign Keys)
-- =====================================================================

CREATE TABLE Departments (
    department_id   INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Students (
    student_id     INT AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(100) NOT NULL,
    dob            DATE,
    gender         ENUM('Male','Female','Other'),
    email          VARCHAR(100) UNIQUE,
    phone_number   VARCHAR(15),
    address        VARCHAR(255),
    admission_date DATE NOT NULL,
    department_id  INT,
    FOREIGN KEY (department_id) REFERENCES Departments(department_id)
        ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE TABLE Faculty (
    faculty_id       INT AUTO_INCREMENT PRIMARY KEY,
    name             VARCHAR(100) NOT NULL,
    email            VARCHAR(100) UNIQUE,
    phone_number     VARCHAR(15),
    experience_years INT DEFAULT 0,          -- needed for the "5 years experience" subquery
    department_id    INT,
    FOREIGN KEY (department_id) REFERENCES Departments(department_id)
        ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE TABLE Courses (
    course_id   INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    faculty_id  INT NULL,                    -- NULL = no faculty assigned
    FOREIGN KEY (faculty_id) REFERENCES Faculty(faculty_id)
        ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE TABLE Enrollments (
    enrollment_id   INT AUTO_INCREMENT PRIMARY KEY,
    student_id      INT NOT NULL,
    course_id       INT NOT NULL,
    enrollment_date DATE NOT NULL,
    -- A student cannot enroll in the same course twice
    CONSTRAINT uq_student_course UNIQUE (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES Students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id)  REFERENCES Courses(course_id)   ON DELETE CASCADE
);

CREATE TABLE Attendance (
    attendance_id   INT AUTO_INCREMENT PRIMARY KEY,
    student_id      INT NOT NULL,
    course_id       INT NOT NULL,
    attendance_date DATE NOT NULL,
    status          ENUM('Present','Absent','Late') NOT NULL,
    FOREIGN KEY (student_id) REFERENCES Students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id)  REFERENCES Courses(course_id)   ON DELETE CASCADE
);

CREATE TABLE Grades (
    grade_id       INT AUTO_INCREMENT PRIMARY KEY,
    student_id     INT NOT NULL,
    course_id      INT NOT NULL,
    marks_obtained DECIMAL(5,2) NOT NULL,
    grade          VARCHAR(2),
    FOREIGN KEY (student_id) REFERENCES Students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id)  REFERENCES Courses(course_id)   ON DELETE CASCADE
);

-- =====================================================================
-- SAMPLE DATA
-- =====================================================================

INSERT INTO Departments (department_name) VALUES
('Computer Science'), ('Mechanical'), ('Electronics'), ('Civil');

INSERT INTO Faculty (name, email, phone_number, experience_years, department_id) VALUES
('Dr. Rajesh Mehta', 'rajesh@college.edu', '9000000001', 12, 1),
('Prof. Anita Sharma', 'anita@college.edu', '9000000002', 6, 1),
('Dr. Suresh Patel', 'suresh@college.edu', '9000000003', 3, 2),
('Prof. Kavita Joshi', 'kavita@college.edu', '9000000004', 8, 3),
('Mr. Amit Verma', 'amit@college.edu', '9000000005', 2, 4);   -- teaches nothing

INSERT INTO Courses (course_name, faculty_id) VALUES
('Database Systems', 1),
('Data Structures', 2),
('Thermodynamics', 3),
('Digital Electronics', 4),
('Machine Learning', NULL);                                   -- no faculty

INSERT INTO Students (name, dob, gender, email, phone_number, address, admission_date, department_id) VALUES
('  Aarav Shah ', '2003-04-12', 'Male',   'aarav@mail.com',  '9111111111', 'Ahmedabad', '2022-07-01', 1),
('Diya Patel',     '2004-01-25', 'Female', 'diya@mail.com',   '9111111112', 'Surat',     '2023-07-01', 1),
('Rohan Mehta',    '2003-09-30', 'Male',   NULL,              '9111111113', 'Vadodara',  '2022-07-01', 2),
('Sneha Iyer',     '2004-06-18', 'Female', 'sneha@mail.com',  '9111111114', 'Rajkot',    '2023-07-01', 3),
('Karan Desai',    '2003-11-05', 'Male',   'karan@mail.com',  '9111111115', 'Surat',     '2021-07-01', 1),
('Pooja Nair',     '2004-02-14', 'Female', NULL,              '9111111116', 'Pune',      '2024-07-01', 4);

INSERT INTO Enrollments (student_id, course_id, enrollment_date) VALUES
(1,1,'2024-07-05'), (1,2,'2024-07-05'),
(2,1,'2024-07-06'), (2,2,'2024-08-02'),
(3,3,'2024-08-10'),
(4,4,'2024-08-12'),
(5,1,'2024-09-01'), (5,2,'2024-09-01');
-- Pooja (6) is not enrolled in any course

INSERT INTO Grades (student_id, course_id, marks_obtained, grade) VALUES
(1,1,95,'A+'), (1,2,88,'A'),
(2,1,78,'B+'), (2,2,82,'A'),
(3,3,35,'F'),
(4,4,60,'C'),
(5,1,92,'A+'), (5,2,30,'F');

-- Attendance: a handful of rows per student/course
INSERT INTO Attendance (student_id, course_id, attendance_date, status) VALUES
(1,1,'2024-09-02','Present'), (1,1,'2024-09-03','Present'), (1,1,'2024-10-04','Present'), (1,1,'2024-10-05','Present'),
(2,1,'2024-09-02','Present'), (2,1,'2024-09-03','Absent'),  (2,1,'2024-10-04','Present'), (2,1,'2024-10-05','Late'),
(3,3,'2024-09-02','Absent'),  (3,3,'2024-09-03','Absent'),  (3,3,'2024-10-04','Present'), (3,3,'2024-10-05','Absent'),
(4,4,'2024-09-02','Present'), (4,4,'2024-09-03','Present'), (4,4,'2024-10-04','Absent'),  (4,4,'2024-10-05','Present'),
(5,1,'2024-09-02','Present'), (5,1,'2024-09-03','Present'), (5,1,'2024-10-04','Present'), (5,1,'2024-10-05','Present');

-- Helper view: overall attendance % per student (Present = attended; Late is NOT counted as present)
CREATE VIEW v_attendance_pct AS
SELECT student_id,
       COUNT(*)                                        AS total_classes,
       SUM(status = 'Absent')                          AS absences,
       ROUND(SUM(status = 'Present') * 100.0 / COUNT(*), 2) AS attendance_pct
FROM Attendance
GROUP BY student_id;

-- =====================================================================
-- 2. CRUD OPERATIONS (Low)
-- =====================================================================

-- Insert
INSERT INTO Students (name, dob, gender, email, phone_number, address, admission_date, department_id)
VALUES ('Neha Gupta', '2004-03-03', 'Female', 'neha@mail.com', '9111111117', 'Mumbai', '2024-07-01', 1);

INSERT INTO Faculty (name, email, phone_number, experience_years, department_id)
VALUES ('Dr. Priya Rao', 'priya@college.edu', '9000000006', 9, 1);

INSERT INTO Courses (course_name, faculty_id) VALUES ('Operating Systems', 6);

INSERT INTO Enrollments (student_id, course_id, enrollment_date) VALUES (7, 6, CURDATE());

-- Update contact details
UPDATE Students
SET email = 'neha.gupta@mail.com', phone_number = '9222222222'
WHERE student_id = 7;

-- Delete a dropped-out student (child rows removed via ON DELETE CASCADE)
DELETE FROM Students WHERE student_id = 7;

-- =====================================================================
-- 3. SQL CLAUSES: WHERE, HAVING, LIMIT (Low)
-- =====================================================================

-- Students in Computer Science
SELECT s.student_id, s.name
FROM Students s
JOIN Departments d ON s.department_id = d.department_id
WHERE d.department_name = 'Computer Science';

-- Top 10 highest-scoring students (by total marks)
SELECT s.student_id, s.name, SUM(g.marks_obtained) AS total_marks
FROM Students s
JOIN Grades g ON s.student_id = g.student_id
GROUP BY s.student_id, s.name
ORDER BY total_marks DESC
LIMIT 10;

-- Students with attendance below 75%
SELECT s.student_id, s.name,
       ROUND(SUM(a.status = 'Present') * 100.0 / COUNT(*), 2) AS attendance_pct
FROM Students s
JOIN Attendance a ON s.student_id = a.student_id
GROUP BY s.student_id, s.name
HAVING attendance_pct < 75;

-- =====================================================================
-- 4. SQL OPERATORS: AND, OR, NOT (Medium)
-- =====================================================================

-- Attendance below 50% AND failing (any course below 40 marks)
SELECT DISTINCT s.student_id, s.name, v.attendance_pct
FROM Students s
JOIN v_attendance_pct v ON s.student_id = v.student_id
JOIN Grades g           ON s.student_id = g.student_id
WHERE v.attendance_pct < 50 AND g.marks_obtained < 40;

-- Scored above 90 OR perfect attendance
SELECT DISTINCT s.student_id, s.name
FROM Students s
LEFT JOIN Grades g           ON s.student_id = g.student_id
LEFT JOIN v_attendance_pct v ON s.student_id = v.student_id
WHERE g.marks_obtained > 90 OR v.attendance_pct = 100;

-- Faculty NOT assigned to any course
SELECT faculty_id, name
FROM Faculty
WHERE faculty_id NOT IN (SELECT faculty_id FROM Courses WHERE faculty_id IS NOT NULL);

-- =====================================================================
-- 5. SORTING & GROUPING: ORDER BY, GROUP BY (Medium)
-- =====================================================================

-- Students alphabetically
SELECT student_id, TRIM(name) AS name FROM Students ORDER BY TRIM(name) ASC;

-- Number of students per department
SELECT d.department_name, COUNT(s.student_id) AS total_students
FROM Departments d
LEFT JOIN Students s ON d.department_id = s.department_id
GROUP BY d.department_id, d.department_name;

-- Average marks per course
SELECT c.course_name, ROUND(AVG(g.marks_obtained), 2) AS avg_marks
FROM Courses c
JOIN Grades g ON c.course_id = g.course_id
GROUP BY c.course_id, c.course_name;

-- =====================================================================
-- 6. AGGREGATE FUNCTIONS (High)
-- =====================================================================

-- Average attendance percentage of all students
SELECT ROUND(AVG(attendance_pct), 2) AS avg_attendance_pct FROM v_attendance_pct;

-- Highest and lowest marks in each course
SELECT c.course_name,
       MAX(g.marks_obtained) AS highest_marks,
       MIN(g.marks_obtained) AS lowest_marks,
       COUNT(g.grade_id)     AS students_graded,
       SUM(g.marks_obtained) AS total_marks
FROM Courses c
JOIN Grades g ON c.course_id = g.course_id
GROUP BY c.course_id, c.course_name;

-- Total students per department
SELECT d.department_name, COUNT(*) AS total_students
FROM Students s
JOIN Departments d ON s.department_id = d.department_id
GROUP BY d.department_name;

-- =====================================================================
-- 7. PRIMARY & FOREIGN KEY RELATIONSHIPS (High)
-- =====================================================================

-- (a) Duplicate enrollment is blocked by UNIQUE (student_id, course_id).
--     This should FAIL with a duplicate-entry error:
-- INSERT INTO Enrollments (student_id, course_id, enrollment_date) VALUES (1, 1, CURDATE());

-- (b) Faculty linked to the courses they teach (Courses.faculty_id -> Faculty.faculty_id)
SELECT f.name AS faculty, c.course_name
FROM Faculty f
JOIN Courses c ON f.faculty_id = c.faculty_id;

-- =====================================================================
-- 8. JOINS (High)
-- =====================================================================

-- INNER JOIN: student details with department
SELECT s.student_id, s.name, s.email, d.department_name
FROM Students s
INNER JOIN Departments d ON s.department_id = d.department_id;

-- LEFT JOIN: students not enrolled in any course
SELECT s.student_id, s.name
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id
WHERE e.enrollment_id IS NULL;

-- RIGHT JOIN: courses with no faculty assigned
SELECT c.course_id, c.course_name
FROM Faculty f
RIGHT JOIN Courses c ON f.faculty_id = c.faculty_id
WHERE f.faculty_id IS NULL;

-- FULL OUTER JOIN (MySQL has none -> LEFT JOIN UNION RIGHT JOIN): students without grades
SELECT s.student_id, s.name, g.grade_id
FROM Students s LEFT JOIN Grades g ON s.student_id = g.student_id
WHERE g.grade_id IS NULL
UNION
SELECT s.student_id, s.name, g.grade_id
FROM Students s RIGHT JOIN Grades g ON s.student_id = g.student_id
WHERE s.student_id IS NULL;

-- =====================================================================
-- 9. SUBQUERIES (High)
-- =====================================================================

-- Students with marks above the overall average
SELECT DISTINCT s.student_id, s.name, g.marks_obtained
FROM Students s
JOIN Grades g ON s.student_id = g.student_id
WHERE g.marks_obtained > (SELECT AVG(marks_obtained) FROM Grades);

-- Courses taught by faculty with at least 5 years of experience
SELECT course_id, course_name
FROM Courses
WHERE faculty_id IN (SELECT faculty_id FROM Faculty WHERE experience_years >= 5);

-- Students who missed more than 10 classes
SELECT student_id, name
FROM Students
WHERE student_id IN (
    SELECT student_id FROM Attendance
    WHERE status = 'Absent'
    GROUP BY student_id
    HAVING COUNT(*) > 10
);

-- =====================================================================
-- 10. DATE & TIME FUNCTIONS (High)
-- =====================================================================

-- Month-wise attendance trend
SELECT MONTH(attendance_date) AS month_no,
       MONTHNAME(attendance_date) AS month_name,
       COUNT(*) AS total_records,
       SUM(status = 'Present') AS present_count
FROM Attendance
GROUP BY MONTH(attendance_date), MONTHNAME(attendance_date)
ORDER BY month_no;

-- Years since admission
SELECT student_id, TRIM(name) AS name, admission_date,
       TIMESTAMPDIFF(YEAR, admission_date, CURDATE()) AS years_since_admission
FROM Students;

-- attendance_date as DD-MM-YYYY
SELECT attendance_id, student_id, DATE_FORMAT(attendance_date, '%d-%m-%Y') AS attendance_date_fmt, status
FROM Attendance;

-- =====================================================================
-- 11. STRING FUNCTIONS (High)
-- =====================================================================

-- Faculty names in uppercase
SELECT faculty_id, UPPER(name) AS faculty_name FROM Faculty;

-- Trim extra spaces from student names (view only)
SELECT student_id, TRIM(name) AS clean_name FROM Students;
-- To permanently fix the data:
-- UPDATE Students SET name = TRIM(name);

-- Replace NULL emails
SELECT student_id, name, IFNULL(email, 'Email Not Provided') AS email FROM Students;
-- (COALESCE(email, 'Email Not Provided') works the same way)

-- =====================================================================
-- 12. WINDOW FUNCTIONS (Very High)
-- =====================================================================

-- Rank students by overall (total) marks
SELECT s.student_id, TRIM(s.name) AS name,
       SUM(g.marks_obtained) AS total_marks,
       RANK()       OVER (ORDER BY SUM(g.marks_obtained) DESC) AS rank_position,
       DENSE_RANK() OVER (ORDER BY SUM(g.marks_obtained) DESC) AS dense_rank_position
FROM Students s
JOIN Grades g ON s.student_id = g.student_id
GROUP BY s.student_id, s.name;

-- Cumulative attendance percentage per course (over time)
WITH daily AS (
    SELECT course_id, attendance_date,
           COUNT(*)            AS total,
           SUM(status='Present') AS present
    FROM Attendance
    GROUP BY course_id, attendance_date
)
SELECT c.course_name, d.attendance_date,
       ROUND(SUM(d.present) OVER (PARTITION BY d.course_id ORDER BY d.attendance_date) * 100.0
           / SUM(d.total)   OVER (PARTITION BY d.course_id ORDER BY d.attendance_date), 2) AS cumulative_attendance_pct
FROM daily d
JOIN Courses c ON c.course_id = d.course_id
ORDER BY c.course_name, d.attendance_date;

-- Running total of students enrolled per month
WITH monthly AS (
    SELECT DATE_FORMAT(enrollment_date, '%Y-%m') AS ym, COUNT(*) AS enrolled
    FROM Enrollments
    GROUP BY DATE_FORMAT(enrollment_date, '%Y-%m')
)
SELECT ym AS month, enrolled,
       SUM(enrolled) OVER (ORDER BY ym) AS running_total
FROM monthly
ORDER BY ym;

-- =====================================================================
-- 13. CASE EXPRESSIONS (Very High)
-- =====================================================================

-- Performance levels
SELECT s.student_id, TRIM(s.name) AS name, c.course_name, g.marks_obtained,
       CASE
           WHEN g.marks_obtained > 90               THEN 'Excellent'
           WHEN g.marks_obtained BETWEEN 75 AND 90  THEN 'Good'
           ELSE 'Needs Improvement'
       END AS performance_level
FROM Grades g
JOIN Students s ON s.student_id = g.student_id
JOIN Courses  c ON c.course_id  = g.course_id;

-- Attendance categories
SELECT s.student_id, TRIM(s.name) AS name, v.attendance_pct,
       CASE
           WHEN v.attendance_pct > 80               THEN 'Regular'
           WHEN v.attendance_pct BETWEEN 50 AND 80  THEN 'Irregular'
           ELSE 'Defaulter'
       END AS attendance_category
FROM Students s
JOIN v_attendance_pct v ON s.student_id = v.student_id;
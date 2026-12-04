# Student Performance & Attendance Tracker (MySQL)

A MySQL database to manage students and faculty, track attendance, store grades and generate reports.

## How to run
```bash
mysql -u root -p < student_tracker.sql
```
Requires **MySQL 8.0+** (window functions and CTEs are used).

## Database Schema

| Table | Columns |
|---|---|
| **Departments** | `department_id` (PK), `department_name` |
| **Students** | `student_id` (PK), `name`, `dob`, `gender`, `email`, `phone_number`, `address`, `admission_date`, `department_id` (FK → Departments) |
| **Faculty** | `faculty_id` (PK), `name`, `email`, `phone_number`, `experience_years`, `department_id` (FK → Departments) |
| **Courses** | `course_id` (PK), `course_name`, `faculty_id` (FK → Faculty, nullable) |
| **Enrollments** | `enrollment_id` (PK), `student_id` (FK), `course_id` (FK), `enrollment_date`, UNIQUE(`student_id`,`course_id`) |
| **Attendance** | `attendance_id` (PK), `student_id` (FK), `course_id` (FK), `attendance_date`, `status` (Present/Absent/Late) |
| **Grades** | `grade_id` (PK), `student_id` (FK), `course_id` (FK), `marks_obtained`, `grade` |

### Relationships
- Department 1 — N Students, Department 1 — N Faculty
- Faculty 1 — N Courses
- Students N — M Courses (through Enrollments)
- Attendance and Grades link a student to a course

## Design notes
- `experience_years` was added to **Faculty** (needed for the "5+ years experience" subquery).
- `UNIQUE (student_id, course_id)` on Enrollments prevents duplicate enrollment.
- `ON DELETE CASCADE` removes a dropped-out student's enrollments, attendance and grades.
- `Courses.faculty_id` is nullable so courses without faculty can exist (RIGHT JOIN task).
- Attendance % = Present ÷ total records × 100 (Late is not counted as Present). Exposed via the view `v_attendance_pct`.
- Failing = marks below 40.
- MySQL has no `FULL OUTER JOIN`, so it is emulated with `LEFT JOIN ... UNION ... RIGHT JOIN`.

## Tasks covered (in `student_tracker.sql`)
1. CRUD operations
2. WHERE / HAVING / LIMIT
3. AND / OR / NOT
4. ORDER BY / GROUP BY
5. Aggregate functions
6. Primary & Foreign key relationships
7. INNER, LEFT, RIGHT, FULL OUTER joins
8. Subqueries
9. Date & time functions
10. String functions
11. Window functions (RANK, cumulative %, running total)
12. CASE expressions
13.

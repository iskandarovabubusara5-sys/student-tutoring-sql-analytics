-- Schema: Student Tutoring Performance Analytics
-- Author: Bubusara Iskandarova

CREATE TABLE students (
    student_id      INTEGER PRIMARY KEY,
    student_name    TEXT NOT NULL,
    grade_level     INTEGER NOT NULL      -- 9, 10, 11, 12
);

CREATE TABLE subjects (
    subject_id      INTEGER PRIMARY KEY,
    subject_name    TEXT NOT NULL         -- Algebra, Geometry, Statistics, Calculus
);

CREATE TABLE sessions (
    session_id      INTEGER PRIMARY KEY,
    student_id      INTEGER NOT NULL,
    subject_id      INTEGER NOT NULL,
    session_date    TEXT NOT NULL,        -- ISO date
    duration_min    INTEGER NOT NULL,
    difficulty_rating INTEGER NOT NULL,   -- 1 (easy) - 5 (hard), student-perceived
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
);

CREATE TABLE assessments (
    assessment_id   INTEGER PRIMARY KEY,
    student_id      INTEGER NOT NULL,
    subject_id      INTEGER NOT NULL,
    assessment_date TEXT NOT NULL,
    score            INTEGER NOT NULL,     -- 0-100
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
);

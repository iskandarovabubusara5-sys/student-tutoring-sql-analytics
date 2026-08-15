"""
Build the tutoring analytics SQLite database with realistic synthetic data.
15 students (matching real tutoring practice), 4 subjects, ~4 months of
sessions and assessments, with a gradual improvement trend baked in for
most students (mirrors the real-world outcome: 20-30% score improvement).
"""
import sqlite3
import random
from datetime import date, timedelta

random.seed(42)

DB_PATH = "tutoring_analytics.db"
SCHEMA_PATH = "schema.sql"

conn = sqlite3.connect(DB_PATH)
cur = conn.cursor()

with open(SCHEMA_PATH) as f:
    cur.executescript(f.read())

student_names = [
    "Aida K.", "Nurlan T.", "Kamila S.", "Bekzat A.", "Zarina M.",
    "Ruslan D.", "Aizhan B.", "Timur K.", "Meerim O.", "Daniyar S.",
    "Aigerim N.", "Erlan T.", "Sabina K.", "Ulan M.", "Dinara A."
]
grade_levels = [9, 10, 10, 11, 9, 12, 11, 10, 9, 11, 12, 10, 9, 11, 12]

subjects = ["Algebra", "Geometry", "Statistics", "Calculus"]

cur.executemany(
    "INSERT INTO students (student_id, student_name, grade_level) VALUES (?, ?, ?)",
    [(i + 1, name, grade_levels[i]) for i, name in enumerate(student_names)]
)
cur.executemany(
    "INSERT INTO subjects (subject_id, subject_name) VALUES (?, ?)",
    [(i + 1, s) for i, s in enumerate(subjects)]
)

start_date = date(2025, 9, 1)
session_id = 1
assessment_id = 1
sessions_rows = []
assessments_rows = []

for student_id in range(1, 16):
    # each student studies 1-2 subjects consistently
    n_subjects = random.choice([1, 1, 2])
    student_subjects = random.sample(range(1, 5), n_subjects)

    for subject_id in student_subjects:
        base_score = random.randint(48, 68)          # starting ability
        improvement_rate = random.uniform(1.5, 3.2)   # points gained per assessment
        n_checkpoints = random.randint(5, 8)

        for week in range(n_checkpoints):
            session_date = start_date + timedelta(weeks=week * 2, days=random.randint(0, 4))

            # 1-3 tutoring sessions between checkpoints
            for _ in range(random.randint(1, 3)):
                s_date = session_date - timedelta(days=random.randint(0, 6))
                sessions_rows.append((
                    session_id, student_id, subject_id, s_date.isoformat(),
                    random.choice([45, 60, 60, 90]),
                    random.randint(2, 5)
                ))
                session_id += 1

            noise = random.uniform(-4, 4)
            score = min(100, max(30, round(base_score + improvement_rate * week + noise)))
            assessments_rows.append((
                assessment_id, student_id, subject_id, session_date.isoformat(), score
            ))
            assessment_id += 1

cur.executemany(
    "INSERT INTO sessions (session_id, student_id, subject_id, session_date, duration_min, difficulty_rating) "
    "VALUES (?, ?, ?, ?, ?, ?)",
    sessions_rows
)
cur.executemany(
    "INSERT INTO assessments (assessment_id, student_id, subject_id, assessment_date, score) "
    "VALUES (?, ?, ?, ?, ?)",
    assessments_rows
)

conn.commit()
print(f"Students: 15")
print(f"Sessions inserted: {len(sessions_rows)}")
print(f"Assessments inserted: {len(assessments_rows)}")
conn.close()

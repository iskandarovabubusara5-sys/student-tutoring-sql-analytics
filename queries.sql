-- ============================================================
-- Student Tutoring Performance Analytics — Query Set
-- Author: Bubusara Iskandarova
-- Demonstrates: JOIN, GROUP BY/aggregates, subqueries, CASE,
--               window functions, date-based trend analysis
-- ============================================================

-- 1. Average score per subject, across all students (JOIN + GROUP BY)
SELECT
    sub.subject_name,
    ROUND(AVG(a.score), 1) AS avg_score,
    COUNT(*) AS num_assessments
FROM assessments a
JOIN subjects sub ON sub.subject_id = a.subject_id
GROUP BY sub.subject_name
ORDER BY avg_score DESC;


-- 2. Per-student improvement: first vs. most recent score, per subject (JOIN + subquery)
SELECT
    st.student_name,
    sub.subject_name,
    first_score.score AS first_score,
    last_score.score  AS latest_score,
    last_score.score - first_score.score AS point_gain
FROM students st
JOIN (
    SELECT student_id, subject_id, score,
           ROW_NUMBER() OVER (PARTITION BY student_id, subject_id ORDER BY assessment_date ASC) AS rn
    FROM assessments
) first_score ON first_score.student_id = st.student_id AND first_score.rn = 1
JOIN (
    SELECT student_id, subject_id, score,
           ROW_NUMBER() OVER (PARTITION BY student_id, subject_id ORDER BY assessment_date DESC) AS rn
    FROM assessments
) last_score ON last_score.student_id = st.student_id
             AND last_score.subject_id = first_score.subject_id
             AND last_score.rn = 1
JOIN subjects sub ON sub.subject_id = first_score.subject_id
ORDER BY point_gain DESC;


-- 3. Students currently scoring below the subject average (subquery)
SELECT
    st.student_name,
    sub.subject_name,
    a.score,
    sub_avg.avg_score
FROM assessments a
JOIN students st ON st.student_id = a.student_id
JOIN subjects sub ON sub.subject_id = a.subject_id
JOIN (
    SELECT subject_id, AVG(score) AS avg_score
    FROM assessments
    GROUP BY subject_id
) sub_avg ON sub_avg.subject_id = a.subject_id
WHERE a.score < sub_avg.avg_score
  AND a.assessment_date = (
        SELECT MAX(a2.assessment_date) FROM assessments a2
        WHERE a2.student_id = a.student_id AND a2.subject_id = a.subject_id
  )
ORDER BY sub.subject_name, a.score ASC;


-- 4. Performance category per latest assessment (CASE WHEN)
SELECT
    st.student_name,
    sub.subject_name,
    a.score,
    CASE
        WHEN a.score >= 85 THEN 'Excelling'
        WHEN a.score >= 70 THEN 'On Track'
        WHEN a.score >= 55 THEN 'Needs Support'
        ELSE 'At Risk'
    END AS performance_band
FROM assessments a
JOIN students st ON st.student_id = a.student_id
JOIN subjects sub ON sub.subject_id = a.subject_id
WHERE a.assessment_date = (
    SELECT MAX(a2.assessment_date) FROM assessments a2
    WHERE a2.student_id = a.student_id AND a2.subject_id = a.subject_id
)
ORDER BY a.score DESC;


-- 5. Total tutoring hours per student and average difficulty rating (JOIN + GROUP BY + aggregate)
SELECT
    st.student_name,
    ROUND(SUM(se.duration_min) / 60.0, 1) AS total_hours,
    ROUND(AVG(se.difficulty_rating), 1)   AS avg_difficulty
FROM sessions se
JOIN students st ON st.student_id = se.student_id
GROUP BY st.student_name
ORDER BY total_hours DESC;


-- 6. Month-over-month average score trend, all subjects (date functions + GROUP BY)
SELECT
    strftime('%Y-%m', assessment_date) AS month,
    ROUND(AVG(score), 1) AS avg_score,
    COUNT(*) AS num_assessments
FROM assessments
GROUP BY month
ORDER BY month;


-- 7. Rank students within each subject by their most recent score (window function)
SELECT
    sub.subject_name,
    st.student_name,
    a.score,
    RANK() OVER (PARTITION BY a.subject_id ORDER BY a.score DESC) AS subject_rank
FROM assessments a
JOIN students st ON st.student_id = a.student_id
JOIN subjects sub ON sub.subject_id = a.subject_id
WHERE a.assessment_date = (
    SELECT MAX(a2.assessment_date) FROM assessments a2
    WHERE a2.student_id = a.student_id AND a2.subject_id = a.subject_id
)
ORDER BY sub.subject_name, subject_rank;

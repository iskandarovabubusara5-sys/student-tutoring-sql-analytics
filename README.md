# Student Tutoring Performance Analytics (SQL)

A SQL analytics project built on data modeled after my own freelance math
tutoring practice (15 students, 4 subjects, one semester of sessions and
assessments). The goal: turn raw session/score logs into insights a tutor
(or a business) could actually act on.

## Business questions answered

1. Which subjects have the strongest/weakest average performance?
2. Which students are improving fastest — and which need more support?
3. Who is currently scoring below the subject average right now?
4. How does tutoring time and difficulty rating relate to outcomes?
5. Is there a measurable month-over-month improvement trend?

## Stack

- SQLite (via Python's built-in `sqlite3`)
- Pure SQL for all analysis — no pandas used for the aggregations themselves

## Project structure

```
schema.sql            -- table definitions (students, subjects, sessions, assessments)
build_db.py            -- generates realistic synthetic data and builds tutoring_analytics.db
queries.sql             -- 7 analysis queries (JOINs, GROUP BY, subqueries, CASE, window functions)
tutoring_analytics.db   -- the resulting SQLite database
```

## Key techniques demonstrated

| # | Query | SQL concepts |
|---|-------|---------------|
| 1 | Average score per subject | `JOIN`, `GROUP BY`, aggregate functions |
| 2 | Per-student point gain (first vs. latest score) | Window function (`ROW_NUMBER`), self-joins on subqueries |
| 3 | Students currently below subject average | Correlated subquery, derived table |
| 4 | Performance banding | `CASE WHEN` |
| 5 | Tutoring hours & difficulty per student | `JOIN`, `GROUP BY`, aggregates |
| 6 | Month-over-month score trend | Date functions (`strftime`), `GROUP BY` |
| 7 | In-subject student ranking | Window function (`RANK() OVER PARTITION BY`) |

## Key insight

Average assessment scores rose from **60.7 → 74.1** (≈22%) over four months
of tutoring — consistent with the 20–30% improvement range observed in
practice. The month-over-month trend query (#6) and the per-student point-gain
query (#2) are what surface this.

## How to reproduce

```bash
python3 build_db.py     # builds tutoring_analytics.db from schema.sql
sqlite3 tutoring_analytics.db < queries.sql   # or run queries individually
```

## Note on the data

Session/assessment records are synthetically generated (see `build_db.py`)
to mirror the real structure and outcome pattern of my tutoring practice,
since the underlying data includes minors' private information that
shouldn't be published. The schema, business questions, and analytical
approach reflect the actual work.

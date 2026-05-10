CREATE OR REPLACE TABLE main.priority_jobs_snapshot AS
SELECT
    jpf.job_id,
    jpf.job_title_short,
    cd.name AS company_name,
    jpf.job_posted_date,
    jpf.salary_year_avg AS salary_year_avg,
    r.priority_lvl,
    CURRENT_TIMESTAMP AS updated_at
    FROM data_jobs.job_postings_fact AS jpf
    LEFT JOIN data_jobs.company_dim AS cd
    ON jpf.company_id = cd.company_id
    JOIN staging.priority_roles AS r
    ON jpf.job_title_short = r.role_name;

SELECT
    job_title_short,
    COUNT(*) as job_count,
    MIN(priority_lvl) AS priority_lvl,
    MIN(updated_at) AS updated_at
FROM main.priority_jobs_snapshot
GROUP BY job_title_short
ORDER BY job_count DESC;


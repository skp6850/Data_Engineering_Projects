CREATE OR REPLACE TABLE staging.job_postings_flat AS
SELECT
    jpf.job_id,
    jpf.job_title,
    jpf.job_title_short,
    jpf.job_work_from_home,
    jpf.job_location,
    jpf.salary_year_avg,
    jpf.job_schedule_type,
    jpf.job_country,
    jpf.job_posted_date,
    jpf.job_no_degree_mention,
    jpf.job_health_insurance,
    jpf.salary_hour_avg,
    cd.name AS company_name
    FROM data_jobs.job_postings_fact AS jpf
    LEFT JOIN data_jobs.company_dim AS cd
    ON jpf.company_id = cd.company_id;

SELECT * FROM staging.job_postings_flat;



CREATE OR REPLACE VIEW staging.priority_jobs_flat_view AS
Select 
    jpf.* from staging.job_postings_flat AS jpf
JOIN staging.priority_roles As r
On jpf.job_title_short = r.role_name
WHERE r.priority_lvl =1;



SELECT
    job_title_short,
    COUNT(*) as job_count
FROM staging.priority_jobs_flat_view
GROUP BY job_title_short
ORDER BY job_count DESC;


Create OR REPLACE TEMPORARY TABLE data_engineer_jobs_temp AS
Select * from staging.priority_jobs_flat_view
Where job_title_short = 'Data Engineer';


SELECT
    job_title_short,
    COUNT(*) as job_count
FROM data_engineer_jobs_temp
GROUP BY job_title_short
ORDER BY job_count DESC;


SELECT COUNT(*) FROM staging.job_postings_flat;
SELECT COUNT(*) FROM staging.priority_jobs_flat_view;
SELECT COUNT(*) FROM data_engineer_jobs_temp;


DELETE FROM staging.job_postings_flat
WHERE job_posted_date < '2024-01-01';

SELECT COUNT(*) FROM staging.job_postings_flat;
SELECT COUNT(*) FROM staging.priority_jobs_flat_view;
SELECT COUNT(*) FROM data_engineer_jobs_temp;


TRUNCATE TABLE staging.job_postings_flat;

INSERT INTO staging.job_postings_flat
SELECT
    jpf.job_id,
    jpf.job_title,
    jpf.job_title_short,
    jpf.job_work_from_home,
    jpf.job_location,
    jpf.salary_year_avg,
    jpf.job_schedule_type,
    jpf.job_country,
    jpf.job_posted_date,
    jpf.job_no_degree_mention,
    jpf.job_health_insurance,
    jpf.salary_hour_avg,
    cd.name AS company_name
    FROM data_jobs.job_postings_fact AS jpf
    LEFT JOIN data_jobs.company_dim AS cd
    ON jpf.company_id = cd.company_id;
    WHERE job_posted_date >'2024-01-01';


SELECT COUNT(*) FROM staging.job_postings_flat;
SELECT COUNT(*) FROM staging.priority_jobs_flat_view;
SELECT COUNT(*) FROM data_engineer_jobs_temp;
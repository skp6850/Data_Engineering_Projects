SELECT *
FROM(
    SELECT *
    FROM job_postings_fact
    WHERE salary_year_avg IS NOT NULL
    OR salary_hour_avg IS NOT NULL
)
LIMIT 10;

-- CTE

WITH valid_salaries AS (
        SELECT *
    FROM job_postings_fact
    WHERE salary_year_avg IS NOT NULL
    OR salary_hour_avg IS NOT NULL
)
SELECT *
FROM valid_salaries
LIMIT 10;


-- Scenario 1 - Subquery in 'Select'
-- Show each job's salary next ot the overall market median:

Select job_title_short,
salary_year_avg,(
    SELECT MEDIAN(salary_year_avg)
    FROM job_postings_fact
)AS market_median_salary
FROM job_postings_fact
WHERE salary_year_avg IS NOT NULL
LIMIT 10;

-- Scenario 2 - Subquery in 'From'
-- Stage only jobs that ae remote before aggregating to determine the remote median salary per job:

Select job_title_short,
MEDIAN(salary_year_avg) as Median_Salary,(
    SELECT MEDIAN(salary_year_avg)
    FROM job_postings_fact
    WHERE job_work_from_home = TRUE
)AS market_remote_median_salary
FROM (
    SELECT job_title_short,
    salary_year_avg
    FROM job_postings_fact
    WHERE job_work_from_home = TRUE
)
GROUP BY job_title_short
LIMIT 10;

-- Scenario 3 - Subquery in 'Where'
-- Keep Only job titles whose median salary is above the ovrall median:

Select job_title_short,
MEDIAN(salary_year_avg) as Median_Salary,(
    SELECT MEDIAN(salary_year_avg)
    FROM job_postings_fact
    WHERE job_work_from_home = TRUE
)AS market_remote_median_salary
FROM (
    SELECT job_title_short,
    salary_year_avg
    FROM job_postings_fact
    WHERE job_work_from_home = TRUE
)as clean_jobs
GROUP BY job_title_short
Having MEDIAN(salary_year_avg) >( SELECT MEDIAN(salary_year_avg)
    FROM job_postings_fact
    WHERE job_work_from_home = TRUE)
LIMIT 10;



-- CTE Example
-- Compare how much more (or less) remote roles pay compared to onsite roles for each job title.
-- Use a CTE to calculte the median salary by title and work arrangement, then compare those medians.


Select 
job_title_short,job_work_from_home,
MEDIAN(salary_year_avg) as market_median_salary
FROM job_postings_fact
GROUP BY job_title_short,job_work_from_home;WITH job_medians AS (
    SELECT 
        job_title_short,
        job_work_from_home,
        MEDIAN(salary_year_avg) AS median_salary
    FROM job_postings_fact
    WHERE salary_year_avg IS NOT NULL
    GROUP BY job_title_short, job_work_from_home
)
SELECT 
    remote.job_title_short,
    remote.median_salary AS remote_median,
    onsite.median_salary AS onsite_median,
    (remote.median_salary - onsite.median_salary) AS salary_diff
FROM job_medians AS remote
JOIN job_medians AS onsite 
    ON remote.job_title_short = onsite.job_title_short
WHERE remote.job_work_from_home = TRUE 
AND onsite.job_work_from_home = FALSE;



Select *
From job_postings_fact AS tgt
WHERE NOT EXISTS (
    SELECT 1
    FROM skills_job_dim AS src 
    WHERE tgt.job_ID = src.job_id
)
ORDER bY job_id;
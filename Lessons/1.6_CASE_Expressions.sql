Select 
    job_title_short,
    salary_hour_avg,
    CASE 
        WHEN  salary_hour_avg <25 THEN 'LOW' 
        WHEN  salary_hour_avg <50 THEN 'MEDIUM'
        ELSE  'HIGH'
    END AS salary_category
FROM job_postings_fact
WHERE salary_hour_avg IS NOT NULL
LIMIT 10;



-- Condtiotnal Aggregation

-- Calculate Median Salaries for Differnet Busckets
    -- < 100K
    -- >= 100K


SELECT 
    Job_title_short,
    COUNT(*) AS total_postings,
    MEDIAN(CASE
        WHEN salary_year_avg < 100000 THEN salary_year_avg
    END) AS low_salary_median,
    MEDIAN(CASE
        WHEN salary_year_avg >= 100000 THEN salary_year_avg
    END) AS high_salary_median
FROM job_postings_fact
WHERE salary_year_avg IS NOT NULL
GROUP BY job_title_short;


-- Final Example: Conditional Calculations
-- Compute a standardized_salary using yearly salary and aadjusted hourly salary (e.g. 2080 hours/year)
-- Categorize salaries into tiers of:
    -- < 75K 'LOW'
    -- 75K -150K 'Medium'
    -- >= 150K 'HIGH'

WITH salaries AS(
SELECT
    job_title_short,
    salary_hour_avg,
    salary_year_avg,
    CASE 
        WHEN salary_year_avg IS NOT NULL THEN  salary_year_avg
        WHEN salary_hour_avg IS NOT NULL THEN  salary_hour_avg * 2080 
    END AS standardized_salary
FROM job_postings_fact
)

SELECT
*,
CASE 
    WHEN standardized_salary <75_000 THEN 'LOW'
    WHEN standardized_salary <150_000 THEN 'MEDIUM'
    ELSE 'HIGH'
END AS salary_bucket
FROM salaries
ORDER BY standardized_salary ASC
LIMIT 10;
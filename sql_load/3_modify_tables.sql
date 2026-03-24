/* ⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️
Database Load Issues (follow if receiving permission denied when running SQL code below)

NOTE: If you are having issues with permissions. And you get error: 

'could not open file "[your file path]\job_postings_fact.csv" for reading: Permission denied.'

1. Open pgAdmin
2. In Object Explorer (left-hand pane), navigate to `sql_course` database
3. Right-click `sql_course` and select `PSQL Tool`
    - This opens a terminal window to write the following code
4. Get the absolute file path of your csv files
    1. Find path by right-clicking a CSV file in VS Code and selecting “Copy Path”
5. Paste the following into `PSQL Tool`, (with the CORRECT file path)

\copy company_dim FROM 'C:\Users\IBRAHIM\Documents\SQL_PROJECT_DATA_JOB_ANALYSIS\files\csv_files\company_dim.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

\copy skills_dim FROM 'C:\Users\IBRAHIM\Documents\SQL_PROJECT_DATA_JOB_ANALYSIS\files\csv_files\skills_dim.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

\copy job_postings_fact FROM 'C:\Users\IBRAHIM\Documents\SQL_PROJECT_DATA_JOB_ANALYSIS\files\csv_files\job_postings_fact.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

\copy skills_job_dim FROM 'C:\Users\IBRAHIM\Documents\SQL_PROJECT_DATA_JOB_ANALYSIS\files\csv_files\skills_job_dim.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

*/

-- NOTE: This has been updated from the video to fix issues with encoding

COPY company_dim
FROM 'C:\Users\IBRAHIM\Documents\SQL_PROJECT_DATA_JOB_ANALYSIS\files\csv_files\company_dim.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

COPY skills_dim
FROM 'C:\Users\IBRAHIM\Documents\SQL_PROJECT_DATA_JOB_ANALYSIS\files\csv_files\skills_dim.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

COPY job_postings_fact
FROM 'C:\Users\IBRAHIM\Documents\SQL_PROJECT_DATA_JOB_ANALYSIS\files\csv_files\job_postings_fact.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

COPY skills_job_dim
FROM 'C:\Users\IBRAHIM\Documents\SQL_PROJECT_DATA_JOB_ANALYSIS\files\csv_files\skills_job_dim.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');
select *
FROM job_postings_fact
LIMIT 100;

SELECT 
    job_title_short as title,
    job_location as location,
    job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'EAT' AS date_time,
    EXTRACT(MONTH FROM JOB_posted_DATE) AS DATE_MONTH
from job_postings_fact

LIMIT 10;

SELECT 
    COUNT(job_id) AS JOB_POSTED_COUNT,
    EXTRACT(MONTH FROM JOB_POSTED_DATE) AS date_month
FROM 
    job_postings_fact
WHERE 
    job_title_short = 'Data Analyst'
GROUP BY
    date_MONTH
ORDER BY
   JOB_POSTED_COUNT DESC;     

create table january_jobs as
 select *
 from job_postings_fact
 where EXTRACT(month from job_posted_date) = 1;
   
create table february_jobs as
 select *
 from job_postings_fact
 where EXTRACT(month from job_posted_date) = 2;

create table march_jobs as
 select *
 from job_postings_fact
 where EXTRACT(month from job_posted_date) = 3;

select job_posted_date
from february_jobs

select
    count(job_id) as number_of_jobs,
case
    when job_location = 'Anywhere' then 'Remote'
    when job_location = 'New York, NY' then 'Local'
    else 'Onsite'
    end as location_category
from job_postings_fact
where job_title_short = 'Data Analyst'
group by location_category;

SELECT *
FROM (
    SELECT *
    FROM JOB_POSTINGS_FACT
    WHERE EXTRACT(MONTH FROM JOB_POSTED_DATE) = 1
) AS JANUARY_JOBS;

WITH JANUARY_JOBS AS(
    SELECT *
    FROM JOB_POSTINGS_FACT
    WHERE EXTRACT(MONTH FROM JOB_POSTED_DATE) = 1
)

SELECT *
FROM JANUARY_JOBS;

SELECT 
    company_id,
    name AS company_name
FROM company_dim
WHERE company_id IN (
    SELECT  
    company_id
    FROM    
    job_postings_fact
    WHERE   
    job_no_degree_mention = true
)



with company_job_count as (
select
company_id,
count(*) as total_jobs
from job_postings_fact
group BY company_id
)

select 
    company_dim.name as company_name,
    company_job_count.total_jobs
from company_dim
left join company_job_count on company_job_count.company_id = company_dim.company_id
ORDER BY total_jobs desc

with remote_job_skills as(
    select    
        skill_id,
        count(*) as skill_count
    from 
        skills_job_dim as skills_to_job
 inner join job_postings_fact as job_postings on job_postings.job_id = skills_to_job.job_id
 where 
    job_postings.job_work_from_home = true and
    job_postings.job_title_short = 'Data Analyst'
 GROUP BY 
    skill_id
)

select 
    skills.skill_id,
    skills as skill_name,
    skill_count
from remote_job_skills
inner join skills_dim as skills on skills.skill_id = remote_job_skills.skill_id
ORDER BY skill_count desc
limit 5;

select 
job_title_short,
company_id,
job_location
from january_jobs
UNION
select
job_title_short,
company_id,
job_location
from february_jobs
UNION
select
job_title_short,
company_id,
job_location
from march_jobs

select 
    job_title_short,
    job_location,
    job_via,
    job_posted_date::DATE,
    salary_year_avg
from (
    select *
    from january_jobs
    union all
    select *
    from february_jobs
    union all
    select *
    from march_jobs
) as quarter1_jobs_postings
where salary_year_avg > 70000 AND
    job_title_short = 'Data Analyst'
ORDER BY salary_year_avg desc;
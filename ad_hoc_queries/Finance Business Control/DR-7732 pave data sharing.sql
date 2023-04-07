-- DATA SHARED HERE: https://docs.google.com/spreadsheets/d/1cu7g5ySubsqgX9wIk-TuDMvVA8MFb_PmOa7dfU8BK-s/edit#gid=0

-- Total number of active employees/contractors with salary
with inv_input as (
    select CONTRACT_ID, round(avg(AMOUNT_USD)) avg_amount_usd
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES
    where STATUS = 'paid'
    and AMOUNT_USD > 0
    group by 1
    having avg_amount_usd > 0
)
select count(1)
from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
join ANALYTICS.DBT_POSTGRES_RDS.FACT_WORK_STATEMENTS ws on ws.CONTRACT_ID = fc.CONTRACT_ID
left join inv_input ii on ii.CONTRACT_ID = fc.CONTRACT_ID
where fc.CLIENT_SIGNED_AT is not null
and fc.CONTRACTOR_SIGNED_AT is not null
and ws.EFFECTIVE_DATE is not null
and fc.EFFECTIVE_DATE is not null
and ws.STATUS in ('active')
and ws.RATE is not null
and (ws.rate != 0 or ii.avg_amount_usd is not null)
and fc.STATUS not in ('cancelled', 'user_cancelled', 'completed');

-- Growth in total number of active employees  / contractors YoY
select DATE, sum(TOTAL_CONTRACTS_ACTIVE), sum(TOTAL_CONTRACTS_PAYABLE)
from ANALYTICS.DBT_SALES.FACT_ORGANIZATION_ACTIVITY
where to_char(date, 'MM') = '03'
group by 1
order by 1 asc;



-- % breakdown of employees/contracts by location (country)
select coalesce(replace(cc.NAME, ',', ''), 'missing') as country, count(1) n_count, round(count(1) / sum(count(1)) over(),4) as pct
from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
join ANALYTICS.DBT_POSTGRES_RDS.FACT_WORK_STATEMENTS ws on ws.CONTRACT_ID = fc.CONTRACT_ID
left join ANALYTICS.DBT.DIM_COUNTRY cc on cc.ALPHA_2 = fc.COUNTRY
where fc.CLIENT_SIGNED_AT is not null
and fc.CONTRACTOR_SIGNED_AT is not null
and ws.EFFECTIVE_DATE is not null
and fc.EFFECTIVE_DATE is not null
and ws.STATUS in ('active')
group by 1
order by 2 desc;

-- % breakdown by most common job titles
select replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') as job_title, count(1) n_count, round(count(1) / sum(count(1)) over(),4) as pct
from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
join ANALYTICS.DBT_POSTGRES_RDS.FACT_WORK_STATEMENTS ws on ws.CONTRACT_ID = fc.CONTRACT_ID
where fc.CLIENT_SIGNED_AT is not null
and fc.CONTRACTOR_SIGNED_AT is not null
and ws.EFFECTIVE_DATE is not null
and fc.EFFECTIVE_DATE is not null
and ws.STATUS in ('active')
and job_title is not null
group by 1
having n_count >= 30
order by 2 desc;

-- % missingness for job title,
select
    case
        when replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') is not null then 'Job title ok'
        else 'no job title'
    end as jt_cat,
    count(1), round(count(1) / sum(count(1)) over(),4) as pct
from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
join ANALYTICS.DBT_POSTGRES_RDS.FACT_WORK_STATEMENTS ws on ws.CONTRACT_ID = fc.CONTRACT_ID
where fc.CLIENT_SIGNED_AT is not null
and fc.CONTRACTOR_SIGNED_AT is not null
and ws.EFFECTIVE_DATE is not null
and fc.EFFECTIVE_DATE is not null
and ws.STATUS in ('active')
group by 1;

-- % missingness for seniority level
select
    case
        when coalesce(fc.SENIORITY_LEVEL::text, fc.SENIORITY_ID::text, fc.SENIORITY_NAME::text, ws.SENIORITY_ID::text) is not null
            or coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME) ilike '%junior%'
            or coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME) ilike '%senior%'
            or coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME) ilike '%principal%'
            or coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME) ilike '%staff%'
            or coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME) ilike '%manager%'
            or coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME) ilike '%head%'
            or coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME) ilike '%VP%'
            or coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME) ilike '%Chief%'
            then 'seniority ok'
        else 'no seniority'
    end as jt_cat,
    count(1), round(count(1) / sum(count(1)) over(),4) as pct
from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
join ANALYTICS.DBT_POSTGRES_RDS.FACT_WORK_STATEMENTS ws on ws.CONTRACT_ID = fc.CONTRACT_ID
where fc.CLIENT_SIGNED_AT is not null
and fc.CONTRACTOR_SIGNED_AT is not null
and ws.EFFECTIVE_DATE is not null
and fc.EFFECTIVE_DATE is not null
and ws.STATUS in ('active')
group by 1;

-- % missingness forlocation (these variables are helpful for our machine learning models to generate accurate benchmarks)
select
    case
        when fc.COUNTRY is not null then 'country ok'
        else 'no country'
    end as jt_cat,
    count(1), round(count(1) / sum(count(1)) over(),4) as pct
from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
join ANALYTICS.DBT_POSTGRES_RDS.FACT_WORK_STATEMENTS ws on ws.CONTRACT_ID = fc.CONTRACT_ID
where fc.CLIENT_SIGNED_AT is not null
and fc.CONTRACTOR_SIGNED_AT is not null
and ws.EFFECTIVE_DATE is not null
and fc.EFFECTIVE_DATE is not null
and ws.STATUS in ('active')
group by 1;

-- seniority breakdown
select level, name, ENABLED
from raw.DEEL_PUBLIC.SENIORITY
order by level;


-- "% breakdown of contracts in the system based on contract type: ongoing_time_based, milestones, time_based, pay_as_you_go_time_based, commission, payg_milestones, payg_tasks, eor, unknown, employee, global_payroll, shield_msa
select
    fc.CONTRACT_TYPE,
    count(1), round(count(1) / sum(count(1)) over(),4) as pct
from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
where fc.CLIENT_SIGNED_AT is not null
and fc.CONTRACTOR_SIGNED_AT is not null
and fc.EFFECTIVE_DATE is not null
and fc.CONTRACT_TYPE in ('ongoing_time_based', 'milestones', 'time_based', 'pay_as_you_go_time_based', 'commission', 'payg_milestones', 'payg_tasks', 'eor',
                         'unknown', 'employee', 'global_payroll', 'shield_msa')
group by 1
order by 2 desc;

-- "Number and % of contracts that are currently active (table for the “status” variable)
-- a) we don't care about salary
select fc.IS_ACTIVE_NOW, count(1) n_count, round(count(1) / sum(count(1)) over(),4) as pct
from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
join ANALYTICS.DBT_POSTGRES_RDS.FACT_WORK_STATEMENTS ws on ws.CONTRACT_ID = fc.CONTRACT_ID
where fc.CLIENT_SIGNED_AT is not null
and fc.CONTRACTOR_SIGNED_AT is not null
and ws.EFFECTIVE_DATE is not null
and fc.EFFECTIVE_DATE is not null
and ws.STATUS in ('active')
group by 1
order by 2 desc;

-- b) we care about salary
with inv_input as (
    select CONTRACT_ID, round(avg(AMOUNT_USD)) avg_amount_usd
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES
    where STATUS = 'paid'
    and AMOUNT_USD > 0
    group by 1
    having avg_amount_usd > 0
)
select fc.IS_ACTIVE_NOW, count(1), round(count(1) / sum(count(1)) over(),4) as pct
from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
join ANALYTICS.DBT_POSTGRES_RDS.FACT_WORK_STATEMENTS ws on ws.CONTRACT_ID = fc.CONTRACT_ID
left join inv_input ii on ii.CONTRACT_ID = fc.CONTRACT_ID
where fc.CLIENT_SIGNED_AT is not null
and fc.CONTRACTOR_SIGNED_AT is not null
and ws.EFFECTIVE_DATE is not null
and fc.EFFECTIVE_DATE is not null
and ws.STATUS in ('active')
and ws.RATE is not null
and (ws.rate != 0 or ii.avg_amount_usd is not null)
group by 1;

-- EOR
-- Number of active and inactive EOR contracts
select fc.IS_ACTIVE_NOW, count(1) n_count, round(count(1) / sum(count(1)) over(),4) as pct
from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
join ANALYTICS.DBT_POSTGRES_RDS.FACT_WORK_STATEMENTS ws on ws.CONTRACT_ID = fc.CONTRACT_ID
where fc.CLIENT_SIGNED_AT is not null
and fc.CONTRACTOR_SIGNED_AT is not null
and ws.EFFECTIVE_DATE is not null
and fc.EFFECTIVE_DATE is not null
and ws.STATUS in ('active')
and fc.CONTRACT_TYPE in ('eor', 'employee')
group by 1
order by 2 desc;

-- Most common job titles and seniority levels for EOR contracts
select replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') as job_title, count(1) n_count, round(count(1) / sum(count(1)) over(),4) as pct
from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
join ANALYTICS.DBT_POSTGRES_RDS.FACT_WORK_STATEMENTS ws on ws.CONTRACT_ID = fc.CONTRACT_ID
where fc.CLIENT_SIGNED_AT is not null
and fc.CONTRACTOR_SIGNED_AT is not null
and ws.EFFECTIVE_DATE is not null
and fc.EFFECTIVE_DATE is not null
and ws.STATUS in ('active')
and job_title is not null
and fc.CONTRACT_TYPE in ('eor', 'employee')
group by 1
having n_count >= 30
order by 2 desc;


select
   case
       when replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') ilike '%junior%' then 'Junior'
       when replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') ilike '%Mid%' then 'Mid'
       when replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') ilike '%Senior%' then 'Senior'
       when replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') ilike '%Lead%' then 'Lead'
       when replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') ilike '%Staff%' then 'Staff'
       when replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') ilike '%Principal%' then 'Principal'
       when replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') ilike '%Director%' then 'Director'
       when replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') ilike '%Head%' then 'Head'
       when replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') ilike '%VP%' then 'VP'
       when replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') ilike '%Chief%' then 'Chief'
       else 'unknown'
   end as eor_seniority, count(1) n_count, round(count(1) / sum(count(1)) over(),4) as pct
from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
join ANALYTICS.DBT_POSTGRES_RDS.FACT_WORK_STATEMENTS ws on ws.CONTRACT_ID = fc.CONTRACT_ID
where fc.CLIENT_SIGNED_AT is not null
and fc.CONTRACTOR_SIGNED_AT is not null
and ws.EFFECTIVE_DATE is not null
and fc.EFFECTIVE_DATE is not null
and ws.STATUS in ('active')
and fc.CONTRACT_TYPE in ('eor', 'employee')
group by 1
order by 2 desc;


-- % missingness in salary fields for EOR contracts
with inv_input as (
    select CONTRACT_ID, round(avg(AMOUNT_USD)) avg_amount_usd
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES
    where STATUS = 'paid'
    and AMOUNT_USD > 0
    group by 1
    having avg_amount_usd > 0
)
select
    case
        when ws.rate != 0 or ii.avg_amount_usd is not null then 'OK'
        else 'not ok'
    end as cat,
    count(1), round(count(1) / sum(count(1)) over(),4) as pct
from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
join ANALYTICS.DBT_POSTGRES_RDS.FACT_WORK_STATEMENTS ws on ws.CONTRACT_ID = fc.CONTRACT_ID
left join inv_input ii on ii.CONTRACT_ID = fc.CONTRACT_ID
where fc.CLIENT_SIGNED_AT is not null
and fc.CONTRACTOR_SIGNED_AT is not null
and ws.EFFECTIVE_DATE is not null
and fc.EFFECTIVE_DATE is not null
and fc.CONTRACT_TYPE in ('eor', 'amployee')
and ws.STATUS in ('active')
and ws.RATE is not null
and fc.STATUS not in ('cancelled', 'user_cancelled', 'completed')
group by 1;


-- N counts of contracts across countries (in which countries does Deel have EOR contracts?)
select replace(coalesce(cc.NAME, 'mising'), ',', '') as country, count(1)
from ANALYTICS.DBT_EOR.FACT_EOR_CONTRACTS eor_c
join ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc on fc.CONTRACT_ID = eor_c.CONTRACT_ID
left join ANALYTICS.DBT.DIM_COUNTRY cc on cc.ALPHA_2 = eor_c.EMPLOYMENT_COUNTRY
where fc.IS_ACTIVE_NOW = true
group by 1
order by 2 desc;


-- [Deel] Employees by Location & Contract Type
select CONTRACT_TYPE, -- replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') as job_title,
       coalesce(replace(cc.NAME, ',', ''), 'missing') as country,
       count(1) n_count
from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
join ANALYTICS.DBT_POSTGRES_RDS.FACT_WORK_STATEMENTS ws on ws.CONTRACT_ID = fc.CONTRACT_ID
join ANALYTICS.dbt.DIM_COUNTRY cc on cc.ALPHA_2 = fc.COUNTRY
where fc.CLIENT_SIGNED_AT is not null
and fc.CONTRACTOR_SIGNED_AT is not null
and ws.EFFECTIVE_DATE is not null
and fc.EFFECTIVE_DATE is not null
and ws.STATUS in ('active')
and fc.CONTRACT_TYPE in ('ongoing_time_based', 'eor', 'employee')
and replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') not in ('Trader', 'Trader/Affiliate', 'Funded Trader', 'Statistician', 'Trading Contractor', 'Tutor', 'Dental CAD/CAM Designer')
and cc.NAME in ('Argentina', 'Brazil', 'Colombia', 'Mexico', 'Italy', 'Germany', 'Spain', 'France', 'Poland',
    'Netherlands', 'Portugal', 'South Africa', 'Australia')
group by 1,2
order by 1,2;


-- [Deel] Job Titles by Location & Contract Type
with main_inp as (
    select CONTRACT_TYPE,
           replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') as job_title,
           coalesce(replace(cc.NAME, ',', ''), 'missing') as country,
           count(1) n_count
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc
    join ANALYTICS.DBT_POSTGRES_RDS.FACT_WORK_STATEMENTS ws on ws.CONTRACT_ID = fc.CONTRACT_ID
    join ANALYTICS.dbt.DIM_COUNTRY cc on cc.ALPHA_2 = fc.COUNTRY
    where fc.CLIENT_SIGNED_AT is not null
    and fc.CONTRACTOR_SIGNED_AT is not null
    and ws.EFFECTIVE_DATE is not null
    and fc.EFFECTIVE_DATE is not null
    and ws.STATUS in ('active')
    and fc.CONTRACT_TYPE in ('ongoing_time_based', 'eor', 'employee')
    and replace(coalesce(fc.JOB_TITLE_NAME, ws.JOB_TITLE_NAME), ',', '') not in ('Trader', 'Trader/Affiliate', 'Funded Trader', 'Statistician', 'Trading Contractor', 'Tutor', 'Dental CAD/CAM Designer')
    and cc.NAME in ('Argentina', 'Brazil', 'Colombia', 'Mexico', 'Italy', 'Germany', 'Spain', 'France', 'Poland',
        'Netherlands', 'Portugal', 'South Africa', 'Australia')
    group by 1,2,3
), rr as (
    select CONTRACT_TYPE, country, job_title, n_count, row_number() over (partition by CONTRACT_TYPE, country order by n_count desc, job_title desc) rn
    from main_inp
    qualify rn <= 4
    order by CONTRACT_TYPE, country, n_count desc
)
select CONTRACT_TYPE, country, listagg(job_title || '('||n_count||')', '; ') as job_titles
from rr
group by 1,2
order by 1,2
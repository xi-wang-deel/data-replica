with avg_salary_per_contract as (
    select
        contract_id,
        avg(coalesce(amount_usd, 0)) as avg_salary
    from analytics.dbt_postgres_rds.fact_invoices
    where status = 'paid'
        and type = 'PAYMENT'
        and team_id is not null
        and is_parent_invoice = false
        and contract_id > 0
    group by 1
)
select
    --contract
    count(c.contract_id) as ct_contract,
    count(case when c.contract_type_group = 'fixed' then c.contract_id end) as ct_contract_fixed,
    count(case when c.contract_type_group = 'payg' then c.contract_id end) as ct_contract_pay_as_you_go,
    count(case when c.contract_type_group = 'eor' then c.contract_id end) as ct_contract_eor,
    count(case when c.contract_type_group = 'milestone' then c.contract_id end) as ct_contract_milestone,
    --organization
    count(distinct c.organization_id) as ct_org,
    count(distinct case when coalesce(o.legal_entity_country_code, o.billing_country_code) is not null then c.organization_id end) as ct_org_country,
    count(distinct case when o.industry is not null then c.organization_id end) as ct_org_industry,
    count(distinct case when o.company_size_segment is not null then c.organization_id end) as ct_org_size,
    --contractor
    count(distinct contractor_profile_id) as ct_contractor,
    count(distinct case when co.country is not null then c.contractor_profile_id end) as ct_contractor_country,
    count(distinct case when co.city is not null then c.contractor_profile_id end) as ct_contractor_city,
    count(distinct case when co.job_title is not null or coalesce(c.job_title_id::text, c.job_title_name) is not null then c.contractor_profile_id end) as ct_contractor_job_title,
    count(distinct case when c.seniority_name is not null and seniority_level != 0 then c.contractor_profile_id end) as ct_contractor_seniority,
    count(distinct case when co.age is not null then c.contractor_profile_id end) as ct_contractor_age,
    --salary
    count(distinct case when s.avg_salary is not null then c.contractor_profile_id end) as ct_contractor_salary
from analytics.dbt_postgres_rds.fact_contracts c
left join analytics.dbt_postgres_rds.dim_organization o
    on c.organization_id = o.organization_id
    and o.account_type = 'Customer'
left join analytics.dbt_postgres_rds.dim_profile co
    on co.profile_id = c.contractor_profile_id
    and co.profile_type = 'contractor'
left join avg_salary_per_contract s
    on s.contract_id = c.contract_id
where c.contract_type != 'employee';

with avg_salary_per_contract as (
    select
        CONTRACTOR_PROFILE_ID,
        avg(coalesce(amount_usd, 0)) as avg_salary
    from analytics.dbt_postgres_rds.fact_invoices
    where status = 'paid'
        and type = 'PAYMENT'
        and team_id is not null
        and is_parent_invoice = false
        and contract_id > 0
        and CONTRACTOR_PROFILE_ID > 0
        and amount_usd > 0
    group by 1
), fx_rate as (
    select
        fxt.to_currency,
        avg(fxt.rate) as avg_fx_rate
    from TRANSFORMATION.DBT.FOREX fxt
    where CONVERSION_DATE >= '2022-06-01'
    group by 1
), main_q as (
    select
           --pr.age_bracket,
           --datediff('months', fc.EFFECTIVE_DATE, current_date()) experience_on_deel_in_months,
           coalesce(pr.COUNTRY, pr.RESIDENTIAL_COUNTRY, fc.COUNTRY) as country,
           round(coalesce(wss.RATE / coalesce(fx.avg_fx_rate, 1) *
               case
                when wss.scale = 'hourly' then 168
                when wss.scale = 'daily' then 30
                when wss.scale = 'weekly' then 4
                when wss.scale = 'biweekly' then 2
                when wss.scale = 'semimonthly' then 2
                when wss.scale = 'monthly' then 1
                else 1
               end, avg_salary)) as salary,
           wss.CURRENCY,
           --coalesce(wss.JOB_TITLE_NAME, fc.JOB_TITLE_NAME) as job_title_name,
           --md5(org.ORGANIZATION_ID) hashed_org_id,
           org.INDUSTRY as org_industry
           --org.COMPANY_SIZE_SEGMENT as org_size,
           --coalesce(org.BILLING_COUNTRY_CODE, org.LEGAL_ENTITY_COUNTRY_CODE) as org_country
    from DEV_ANALYTICS.DBT_POSTGRES_RDS.DIM_PROFILE pr
    join ANALYTICS.DBT_POSTGRES_RDS.DIM_USER usr on usr.USER_ID = pr.USER_ID
    join ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc on fc.CONTRACTOR_PROFILE_ID = pr.PROFILE_ID
    join TRANSFORMATION.DEEL_PUBLIC.WORK_STATEMENTS_SNAPSHOT wss on wss.CONTRACT_ID = fc.CONTRACT_ID
    join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = pr.LAST_ORGANIZATION_ID
    left join avg_salary_per_contract ss on ss.CONTRACTOR_PROFILE_ID = pr.PROFILE_ID
    join fx_rate fx on fx.to_currency = wss.CURRENCY
    where fc.STATUS in ('in_progress', 'completed')
    and wss._FIVETRAN_DELETED = false and wss.DELETED_AT is null and wss.DBT_VALID_TO is null and wss.STATUS = 'active'
    and coalesce(wss.JOB_TITLE_NAME, fc.JOB_TITLE_NAME) is not null
), salary_bucketed as (
    select
           country, salary, CURRENCY, org_industry
           /* age_bracket, experience_on_deel_in_months, country, job_title_name,
           case
            when salary between 0 and 100 then '1) 0 - 100'
            when salary between 101 and 500 then '2) 100 - 500'
            when salary between 501 and 1000 then '3) 501 - 1000'
            when salary between 1001 and 2000 then '4) 1001 - 2000'
            when salary between 2001 and 5000 then '5) 2001 - 5000'
            when salary between 5001 and 7000 then '6) 5001 - 7000'
            when salary between 7001 and 10000 then '7) 7001 - 10000'
            when salary between 10001 and 50000 then '8) 10001 - 50000'
            when salary between 50001 and 70000 then '9) 50001 - 70000'
            when salary between 70001 and 100000 then '10) 70001 - 100000'
            when salary > 100000 then '11) 100000+'
           end as salary,
           CURRENCY, hashed_org_id, org_industry, org_size, org_country */
    from main_q
    where salary between 1 and 999999

), final_q as (
    select *, count(1) number_of_contracts
    from salary_bucketed
    group by 1,2,3,4--,5,6,7,8,9,10
)

select * from final_q order by 5 desc;
select
       case
           when number_of_contracts = 1 then '1) Only 1 contract'
           when number_of_contracts = 2 then '2) Only 2 contracts'
           when number_of_contracts between 3 and 5 then '3) 3-5'
           when number_of_contracts between 6 and 10 then '4) 6-10'
           when number_of_contracts between 11 and 20 then '5) 11-20'
           when number_of_contracts between 21 and 50 then '6) 21-50'
           when number_of_contracts between 51 and 500 then '6) 51-500'
       end as bucket_name,
       count(1) number_of_groups_in_bucket, sum(number_of_contracts) number_of_contracts_in_bucket,
       sum(sum(number_of_contracts)) over() total
from final_q
group by 1
order by 1
;


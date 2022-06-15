{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "public_relations",
    tags = ["hourly", "public_relations"]
) }}

with months_base as (
    select distinct date_trunc('month', date) as month
    from {{ ref('dim_date') }}
    where 
        date_trunc('month', date) >= '2019-01-01'
        and date_trunc('month', date) <= date_trunc('month', current_date())
),

conversion as (
    select 
        fxt.conversion_date::date as start_date_fx, 
        fxt.from_currency, 
        fxt.to_currency,
        avg(fxt.rate) as rate
    from {{ ref('forex') }} fxt
    group by 1, 2, 3
),

invoices as (
    select
        contract_id,
        avg(amount) as average_invoice_amount
    from {{ ref('base_invoices') }}
    group by 1
),

contract_salaries as (
    select
        c.contract_id,
        case 
            when ifnull(ws.rate, 0) = 0 then i.average_invoice_amount 
            else ws.rate
        end as ws_rate,
        case 
            when ifnull(ws.rate, 0) = 0
                or ws.scale = 'custom' 
                or ws.scale is null then ws.cycle_scale 
            else ws.scale 
        end as ws_scale,
        case 
            when ws_scale = 'hourly' then 2048  -- 8 hours in a day
            when ws_scale = 'daily' then 256
            when ws_scale = 'weekly' then 52
            when ws_scale = 'biweekly' then 26
            when ws_scale = 'semimonthly' then 24
            when ws_scale = 'monthly' then 12
            when ws_scale = 'annual' then 1
        end as month_scaling,
        coalesce(ec.salary, ws_rate * month_scaling) / fxcs.rate as annual_salary_usd
    from 
        {{ ref('fact_contracts') }} c
        left join {{ ref('base_eor_contracts') }} ec
            on c.contract_id = ec.contract_id
        left join {{ active_snapshot('work_statements_snapshot') }} as ws
            on ws.contract_id = c.contract_id
            and ws.status = 'active'
        left join conversion fxcs
            on fxcs.to_currency = c.currency
            and fxcs.start_date_fx = c.created_at::date
        left join invoices i 
            on i.contract_id = c.contract_id
),

contract_country_statistics as (
    select
        date_trunc('month', c.date) as month,
        coalesce(org.billing_country_code, org.legal_entity_country_code, cli.country) as hiring_country,
        c.country,
        c.state,
        coalesce(c.job_title_name, ec.job_title) as job_title,
        org.industry,
        con.age_bracket,
        count_if(c.is_month_last_day_or_now = 1) as total_workers,
        count_if(c.country != hiring_country and c.is_month_last_day_or_now = 1) as total_remote_workers,
        count_if(date(c.start_date) = c.date) as total_new_workers,
        count_if(date(c.start_date) = c.date and c.country != hiring_country) as total_new_remote_workers,
        sum(case when c.is_month_last_day_or_now = 1 then csal.annual_salary_usd else 0 end) as total_workers_salary,
        sum(case when c.country != hiring_country and c.is_month_last_day_or_now = 1 then csal.annual_salary_usd else 0 end) as total_remote_workers_salary,
        sum(case when date(c.start_date) = c.date then csal.annual_salary_usd else 0 end) as total_new_workers_salary,
        sum(case when date(c.start_date) = c.date and c.country != hiring_country then csal.annual_salary_usd else 0 end) as total_new_remote_workers_salary,
        count(distinct case when c.is_month_last_day_or_now = 1 then c.organization_id end) as total_hiring_organizations,
        count(distinct case when c.country != hiring_country and c.is_month_last_day_or_now = 1 then c.organization_id end) as total_hiring_organizations_remote_workers,
        count(distinct case when date(c.start_date) = c.date then c.organization_id end) as total_hiring_organizations_new_workers,
        count(distinct case when date(c.start_date) = c.date and c.country != hiring_country then c.organization_id end) as total_hiring_organizations_new_remote_workers
    from 
        {{ ref('fact_contracts_activity') }} c
        left join {{ ref('dim_profile') }} con
            on c.contractor_profile_id = con.profile_id
        left join {{ ref('dim_profile') }} cli
            on c.client_profile_id = cli.profile_id
        left join {{ ref('dim_organization') }} org
            on c.organization_id = org.organization_id
        left join {{ ref('base_eor_contracts') }} ec
            on c.contract_id = ec.contract_id
        left join contract_salaries csal
            on c.contract_id = csal.contract_id
            and csal.month_scaling is not null
    where c.contract_type not in ('employee', 'shield_msa')
    group by 1,2,3,4,5,6,7
)

select
    -- grouping fields
    m.month,
    ccs.hiring_country,
    ccs.country,
    ccs.state,
    ccs.job_title,
    ccs.industry,
    ccs.age_bracket,
    -- measures
    coalesce(ccs.total_workers, 0) as total_workers,
    coalesce(ccs.total_remote_workers, 0) as total_remote_workers,
    coalesce(ccs.total_new_workers, 0) as total_new_workers,
    coalesce(ccs.total_new_remote_workers, 0) as total_new_remote_workers,
    coalesce(ccs.total_workers_salary, 0) as total_workers_salary,
    coalesce(ccs.total_remote_workers_salary, 0) as total_remote_workers_salary,
    coalesce(ccs.total_new_workers_salary, 0) as total_new_workers_salary,
    coalesce(ccs.total_new_remote_workers_salary, 0) as total_new_remote_workers_salary,
    coalesce(ccs.total_hiring_organizations, 0) as total_hiring_organizations,
    coalesce(ccs.total_hiring_organizations_remote_workers, 0) as total_hiring_organizations_remote_workers,
    coalesce(ccs.total_hiring_organizations_new_workers, 0) as total_hiring_organizations_new_workers,
    coalesce(ccs.total_hiring_organizations_new_remote_workers, 0) as total_hiring_organizations_new_remote_workers
from 
    months_base m
    left join contract_country_statistics ccs
        on m.month = ccs.month

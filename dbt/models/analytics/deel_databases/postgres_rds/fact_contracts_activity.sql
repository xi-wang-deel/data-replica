-- fact_contracts_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['daily']
) }}

-- This should probably read from contract_snapshots instead of fact_contracts. Will look into re-write

with active_eor_payrolls as (
    select distinct
        d.date,
        p.eor_contract_id
    from {{ ref('eor_payrolls_snapshot') }} as p
    join {{ ref('dim_date') }} as d 
        on d.date between p.start_at and p.ends_at
    where
        p.status in ('completed', 'locked', 'active')
        and p.deleted_at is null
        and p.eor_contract_id is not null
),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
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
        coalesce(ec.salary, ws_rate * month_scaling) / fxcs.fx_rate as annual_salary_in_usd,
        case
            -- Remove > $2M (want trends) and payg skew
            when c.contract_type in ('payg_tasks', 'pay_as_you_go_time_based', 'payg_milestones') and annual_salary_in_usd >= 1000000 then null
            when annual_salary_in_usd >= 2000000 then null
            else annual_salary_in_usd
        end as annual_salary_usd
    from 
        {{ ref('fact_contracts') }} c
        left join {{ ref('base_eor_contracts') }} ec
            on c.contract_id = ec.contract_id
        left join {{ ref('stg_deel_public__work_statements') }} as ws
            on ws.contract_id = c.contract_id
            and ws.status = 'active'
        left join conversion fxcs
            on fxcs.to_currency = c.currency
            and fxcs.conversion_date = c.created_at::date
        left join invoices i 
            on i.contract_id = c.contract_id
),


active_contracts as (
    select 
        d.date,
        case
            when d.date = last_day(d.date) and date_trunc('month', d.date) != date_trunc('month', current_date()) then 1
            when d.date = current_date() then 1
            else 0
        end as is_month_last_day_or_now,
        case
            when d.date = last_day(d.date, 'quarter') and date_trunc('quarter', d.date) != date_trunc('quarter', current_date()) then 1
            when d.date = current_date() then 1
            else 0
        end as is_end_of_quarter_or_now,
        c.contract_id,
        c.client_profile_id,
        c.contractor_profile_id,
        c.team_id,
        c.is_shielded,
        c.organization_id,
        'https://admin.deel.network/contracts/' || c.contract_oid as admin_dash_link,
        c.contract_type,
        c.status as contract_status,
        c.completed_at as completed_date,
        c.country,
        c.state,
        c.currency,
        c.job_title_name,
        coalesce(ec.late_start_date, ec.start_date, c.effective_date) as start_date,
        cli.email as client_email,
        cli.name as client_name,
        cli.country as client_country,
        cli.last_organization_id as client_last_organization_id,
        con.email as contractor_email,
        con.name as contractor_name,
        con.country as contractor_country,
        org.name as company_name,
        lag(d.date) over(partition by c.contract_id order by d.date asc) as previous_date,
        lag(d.date) over(partition by c.contract_id order by d.date desc) as next_date,
        -- EOR Fields
        ec.employment_country,
        ec.employment_state,
        eor.eor_name,
        eor.eor_legal_name,
        eor.eor_type,
        eor.is_internal as eor_is_internal,
        case
            when ec.is_termination_in_progress = 1 and d.date = current_date() then 'termination_in_progress'
            when ec.first_deposit_paid_at is null then 'awaiting_deposit'
            when ec.actual_start_date > current_date() then 'start_date_in_future'
            else 'live_employee'
        end as eor_active_type,
        et.type as eor_termination_type,
        iff(p.eor_contract_id is null, false, true) as is_payroll_active,
        -- PR fields
        coalesce(c.job_title_name, ec.job_title) as job_title,
        case
            when coalesce(c.job_title_name, ec.job_title) ilike '%software%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%front-end%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%frontend%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%front end%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%back-end%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%backend%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%back end%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%full-stack%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%fullstack%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%full stack%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%devops%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%developer%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%mobile engineer%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%android engineer%'
                then 'Software Engineer'
            when coalesce(c.job_title_name, ec.job_title) ilike '%qa engineer%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%quality assurance%'
                or coalesce(c.job_title_name, ec.job_title) like '%QA%'
                then 'QA Engineer'
            when coalesce(c.job_title_name, ec.job_title) ilike '%marketing%'
                then 'Marketing'
            when coalesce(c.job_title_name, ec.job_title) ilike '%product%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%project manager%'
                then 'Product'
            when coalesce(c.job_title_name, ec.job_title) ilike '%account manager%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%account executive%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%sdr%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%sales%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%business development%'
                then 'Sales'
            when coalesce(c.job_title_name, ec.job_title) ilike '%assistant%'
                then 'Assistant'
            when coalesce(c.job_title_name, ec.job_title) ilike '%customer success%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%csm%'
                then 'Success'
            when coalesce(c.job_title_name, ec.job_title) ilike '%financial%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%finance%'
                then 'Finance'
            when coalesce(c.job_title_name, ec.job_title) ilike '%trader%'
                then 'Traders'
            when coalesce(c.job_title_name, ec.job_title) ilike '%statistician%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%machine learning%'
                then 'Research'
            when coalesce(c.job_title_name, ec.job_title) ilike '%content%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%editor%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%writer%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%animator%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%artist%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%influencer%'
                then 'Content'
            when coalesce(c.job_title_name, ec.job_title) ilike '%csr%'
                 or coalesce(c.job_title_name, ec.job_title) ilike '%customer service%'
                 or coalesce(c.job_title_name, ec.job_title) ilike '%customer support%'
                then 'Customer Support'
            when coalesce(c.job_title_name, ec.job_title) ilike '%recruiter%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%talent%'
                then 'Recruiting'
            when coalesce(c.job_title_name, ec.job_title) ilike '%agent%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%teammate%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%contractor%'
                then 'General worker'
            when coalesce(c.job_title_name, ec.job_title) ilike '%consult%'
                then 'Consulting'
            when coalesce(c.job_title_name, ec.job_title) ilike '%tutor%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%teacher%'
                then 'Teaching'
            when coalesce(c.job_title_name, ec.job_title) ilike '%designer%'
                then 'Design'
            when coalesce(c.job_title_name, ec.job_title) ilike '%data engineer%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%data analyst%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%data scientist%'
                or coalesce(c.job_title_name, ec.job_title) ilike 'analyst%'
                then 'Data'
            when coalesce(c.job_title_name, ec.job_title) ilike '%operations%'
                then 'Operations'
            when coalesce(c.job_title_name, ec.job_title) ilike '%accounting%'
                or coalesce(c.job_title_name, ec.job_title) ilike '%accountant%' then 'Accountant'
            when coalesce(c.job_title_name, ec.job_title) like '%AI %'
                or coalesce(c.job_title_name, ec.job_title) like '%artificial intelligence%' then 'AI'
            else 'Other'
        end as job_title_group,
        coalesce(iff(org.billing_country_code = 'Unknown', null, org.billing_country_code),
                iff(org.legal_entity_country_code = 'Unknown', null, org.legal_entity_country_code), 
                cli.country) as hiring_country,
        csal.annual_salary_usd,
        case
            when d.date < '2023-10-01'
                and org.legal_entity_country_code not in ('US', 'CA')
                and c.contract_type not in ('eor', 'payg_milestones', 'milestones', 'ongoing_time_based', 'payg_tasks', 'pay_as_you_go_time_based', 'time_based')
                and c.country not in {{ list_bgc_eligible_countries() }}
                then false
            else true
        end as is_background_check_eligible,
        coalesce(bc.contract_id is not null, false) as has_background_check
    from 
        {{ ref('dim_date') }} d
        left join {{ ref('fact_contracts') }} c
            on greatest(c.client_signed_at, c.contractor_signed_at) <= d.date  -- 'in_progress' from here onwards
            and (c.client_signed_at is not null and c.contractor_signed_at is not null)  -- contract started
            and c.contract_id > 0
            and (
                (c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')  -- finished or still 'in_progress'
                    and c.completed_at is null)
                or (c.status in ('completed', 'cancelled', 'user_cancelled')
                    and c.completed_at >= d.date)
                )
        left join {{ ref('dim_team') }} as ts
            on ts.team_id = c.team_id
        left join {{ ref('dim_organization') }} as org
            on ts.organization_id = org.organization_id
        left join {{ ref('stg_deel_public__profile') }} cli
            on c.client_profile_id = cli.profile_id
        left join {{ ref('stg_deel_public__profile') }} con
            on c.contractor_profile_id = con.profile_id
        -- EOR joins
        left join {{ ref('fact_eor_contracts') }} ec
            on ec.contract_id = c.contract_id
        left join {{ ref('dim_eors') }} eor
            on ec.eor_id = eor.eor_id
        left join active_eor_payrolls p
            on p.eor_contract_id = ec.eor_contract_id
            and p.date = d.date
        left join contract_salaries csal
            on c.contract_id = csal.contract_id
        left join {{ ref('eor_termination_flows') }} et
            on et.eor_contract_id = ec.eor_contract_id
            and et.status != 'CANCELLED'
        left join {{ ref('fact_background_checks') }} as bc
            on bc.contract_id = c.contract_id
            and d.date >= bc.created_at
            and c.status not in ('completed', 'user_cancelled', 'cancelled')
    where 
        d.date <= current_date()
        and c.contract_id > 0
)

select
    date,
    is_month_last_day_or_now,
    is_end_of_quarter_or_now,
    contract_id,
    client_profile_id,
    contractor_profile_id,
    organization_id,
    team_id,
    is_shielded,
    admin_dash_link,
    contract_type,
    contract_status,
    completed_date,
    start_date,
    iff(contract_type in ('employee', 'shield_msa'), true, false) as is_msa,
    iff(to_char(date, 'YYYY-MM') < to_char(start_date + interval '1 months', 'YYYY-MM'), true, false) as is_new_contract,
    client_email,
    client_name,
    client_country,
    client_last_organization_id,
    contractor_email,
    contractor_name,
    contractor_country,
    company_name,
    previous_date,
    next_date,
    is_background_check_eligible,
    has_background_check,
    -- EOR Fields
    employment_country,
    employment_state,
    eor_name,
    eor_legal_name,
    eor_type,
    eor_is_internal,
    eor_active_type,
    eor_termination_type,
    is_payroll_active,
    country,
    state,
    currency,
    job_title_name,
    case when previous_date is null or previous_date < date - interval '1 day' then 'activated_contract'
         when next_date is null and date < current_date() then 'deactivated_contract'
    end as is_activated_or_deactivated,
    job_title,
    job_title_group,
    hiring_country,
    annual_salary_usd
from active_contracts

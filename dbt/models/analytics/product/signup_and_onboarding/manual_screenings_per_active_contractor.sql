-- manual_screenings_per_active_contractor.sql

{{ config(
materialized = "table",
database = env_var('SNOWFLAKE_ANALYTICS_DB'),
schema = "product",
tags = ["hourly", "product"]
) }}

with screenings as (
select
    date_trunc('month', fs.created_at) as month,
    count(distinct fs.screening_id) as total_screenings
from {{ ref('fact_screenings') }} fs
inner join {{ ref('dim_profile') }} dp on dp.profile_id = fs.entity_id
where fs.created_at is not null
and fs.status in ('passed', 'failed', 'pending', 'approved', 'rejected')
and fs.type = 'customVerification'
group by 1
order by 1
),

contractor_invoices_paid_at as (
    select
        date_trunc('day', paid_at) as date,
        contractor_profile_id,
        count(*) as count_total_invoices_paid_at
    from {{ ref('base_invoices') }}
    where
        is_paid = true
        and contractor_profile_id is not null
        and type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    group by 1,2
),

active_contractors_and_eor as (
    select
        date_trunc('month', aca.date) as month,
        count(distinct aca.contractor_profile_id) as total_active_contractors
    from {{ ref('all_contracts_activity') }} aca
        inner join contractor_invoices_paid_at i
            on aca.contractor_profile_id = i.contractor_profile_id and aca.date = i.date
    where aca.date <= current_date
        and i.count_total_invoices_paid_at > 0
    group by 1
),

new_contractors_and_eor as ( -- we define the new ones as who finished the sign up process
    select
        date_trunc(month, current_step_completed_datetime) as signup_completed_at,
        count(distinct profile_id) as new_contractors_and_eor
    from {{ ref('dim_signup_and_onboarding_steps') }}
    where current_step = 'PROFILE_COMPLETED'
    and profile_type in ('contractor', 'eor')
    group by 1
    order by 1
)

select
    coalesce(sc.month, ac.month, nce.signup_completed_at) as month,
    sc.total_screenings,
    ac.total_active_contractors,
    nce.new_contractors_and_eor
from active_contractors_and_eor ac
full outer join screenings sc on sc.month = ac.month
full outer join new_contractors_and_eor nce on nce.signup_completed_at = ac.month
order by 1

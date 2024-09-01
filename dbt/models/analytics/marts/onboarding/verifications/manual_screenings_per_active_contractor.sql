-- manual_screenings_per_active_contractor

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
    from {{ ref('fact_screenings') }} as fs
        inner join {{ ref('dim_profile') }} as dp on fs.entity_id = dp.profile_id
    where
        fs.created_at is not null
        and fs.status in ('passed', 'failed', 'pending', 'approved', 'rejected')
        and fs.type = 'customVerification'
    group by 1
),

active_contractors_and_eor as (
    select
        date_trunc('month', date) as month,
        count(distinct worker_profile_id) as total_active_contractors
    from {{ ref('int_all_contracts_activity') }}
    where
        worker_profile_id is not null
        and is_active_on_date = true
        and count_total_invoices_paid_at_per_worker > 0
        and date <= current_date
    group by 1
),

new_contractors_and_eor as ( -- we define the new ones as who finished the sign up process
    select
        date_trunc(month, current_step_completed_at)::date as signup_completed_at,
        count(profile_id) as new_contractors_and_eor
    from {{ ref('int_signup_and_onboarding_pivoted') }}
    where
        current_step = 'PROFILE_COMPLETED'
        and profile_type in ('contractor', 'eor')
    group by 1
),

final as (
    select
        coalesce(sc.month, ac.month, nce.signup_completed_at) as month,
        sum(sc.total_screenings) as total_screenings,
        sum(ac.total_active_contractors) as total_active_contractors,
        sum(nce.new_contractors_and_eor) as new_contractors_and_eor
    from active_contractors_and_eor as ac
        full outer join screenings as sc on ac.month = sc.month
        full outer join new_contractors_and_eor as nce on ac.month = nce.signup_completed_at
    group by 1
)

select * from final

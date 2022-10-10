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

active_contractors_and_eor as (
select
    date_trunc('month', day) as month,
    count(distinct contractor_id) as total_active_contractors
from {{ ref('fact_contractor_activity') }}
where day <= current_date
and count_total_invoices_paid_at > 0
group by 1
)

select
    coalesce(sc.month, ac.month) as month,
    sc.total_screenings,
    ac.total_active_contractors
from active_contractors_and_eor ac
full outer join screenings sc on sc.month = ac.month
{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with dates as (
select distinct
    date_trunc(week,date)::date as date_week
from {{ ref('dim_date') }}
where date::date >= '2022-07-01' and date::date <= current_date()
order by 1
),

signed_up as (
select
    date_trunc(week,created_at)::date as date,
    profile_type,
    count(distinct case when created_at is not null then profile_id end) as count_signed_up
from {{ ref('signup_and_onboarding') }}
group by 1,2

union all

select
    date_trunc(week,created_date) as date,
    profile_type,
    count(distinct case when created_date is not null then organization_id end) as count_signed_up
from {{ ref('fact_signup_and_onboarding_organizations') }}
group by 1,2
order by 1,2
),

onboarded as (
select
    date_trunc(week,onboarding_completed_datetime)::date as date,
    profile_type,
    count(distinct case when onboarding_completed_datetime is not null then profile_id end) as count_onboarded
from {{ ref('signup_and_onboarding') }}
group by 1,2

union all

select
    date_trunc(week,onboarding_completed_datetime) as date,
    profile_type,
    count(distinct case when onboarding_completed_datetime is not null then organization_id end) as count_onboarded_orgs
from {{ ref('fact_signup_and_onboarding_organizations') }}
group by 1,2
order by 1,2
),

activated as (
select
    date_trunc(week,first_received_payment_at)::date as date,
    profile_type,
    count(distinct case when first_received_payment_at is not null then profile_id end) as count_activated
from {{ ref('signup_and_onboarding') }}
group by 1,2

union all

select
    date_trunc(week,first_paid_invoice_at) as date,
    profile_type,
    count(distinct case when first_paid_invoice_at is not null then organization_id end) as count_activated_orgs
from {{ ref('fact_signup_and_onboarding_organizations') }}
group by 1,2
order by 1,2
)

select
    d.date_week,
    o.profile_type,
    s.count_signed_up,
    o.count_onboarded,
    a.count_activated
from dates d
left join onboarded o on o.date = d.date_week
left join activated a on a.date = o.date and o.profile_type = a.profile_type
left join signed_up s on s.date = o.date and s.profile_type = a.profile_type
where d.date_week is not null
order by 1,2
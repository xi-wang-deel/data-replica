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
    'no tier' as tier,
    count(distinct case when created_at is not null then profile_id end) as count_signed_up
from {{ ref('signup_and_onboarding') }}
group by 1,2,3

union all

select
    date_trunc(week,fo.created_date) as date,
    fo.profile_type,
    ifnull(dio.cs_customer_tier, 'no tier') as tier,
    count(distinct case when fo.created_date is not null then fo.organization_id end) as count_signed_up
from {{ ref('fact_signup_and_onboarding_organizations') }} fo
left join {{ ref('dim_organization') }} dio on dio.organization_id = fo.organization_id
group by 1,2,3
order by 1,2,3
),

signup_completed as (
select
    date_trunc(week,signup_completed_datetime)::date as date,
    profile_type,
    'no tier' as tier,
    count(distinct case when signup_completed_datetime is not null then profile_id end) as count_signup_completed
from {{ ref('signup_and_onboarding') }}
group by 1,2,3

union all

select
    date_trunc(week,fo.signup_completed_datetime) as date,
    fo.profile_type,
    ifnull(dio.cs_customer_tier, 'no tier') as tier,
    count(distinct case when fo.signup_completed_datetime is not null then fo.organization_id end) as count_signup_completed
from {{ ref('fact_signup_and_onboarding_organizations') }} fo
left join {{ ref('dim_organization') }} dio on dio.organization_id = fo.organization_id
group by 1,2,3
order by 1,2,3
),

onboarded as (
select
    date_trunc(week,onboarding_completed_datetime)::date as date,
    profile_type,
    'no tier' as tier,
    count(distinct case when onboarding_completed_datetime is not null then profile_id end) as count_onboarded
from {{ ref('signup_and_onboarding') }}
group by 1,2,3

union all

select
    date_trunc(week,fo.onboarding_completed_datetime) as date,
    fo.profile_type,
    ifnull(dio.cs_customer_tier, 'no tier') as tier,
    count(distinct case when fo.onboarding_completed_datetime is not null then fo.organization_id end) as count_onboarded_orgs
from {{ ref('fact_signup_and_onboarding_organizations') }} fo
left join {{ ref('dim_organization') }} dio on dio.organization_id = fo.organization_id
group by 1,2,3
order by 1,2,3
),

activated as (
select
    date_trunc(week,first_received_payment_at)::date as date,
    profile_type,
    'no tier' as tier,
    count(distinct case when first_received_payment_at is not null then profile_id end) as count_activated
from {{ ref('signup_and_onboarding') }}
group by 1,2

union all

select
    date_trunc(week,fo.first_paid_invoice_at) as date,
    fo.profile_type,
    ifnull(dio.cs_customer_tier, 'no tier') as tier,
    count(distinct case when fo.first_paid_invoice_at is not null then fo.organization_id end) as count_activated_orgs
from {{ ref('fact_signup_and_onboarding_organizations') }} fo
left join {{ ref('dim_organization') }} dio on dio.organization_id = fo.organization_id
group by 1,2,3
order by 1,2,3
)

select
    distinct
    d.date_week,
    s.profile_type,
    s.tier,
    s.count_signed_up,
    sc.count_signup_completed,
    o.count_onboarded,
    a.count_activated
from dates d
left join signed_up s on s.date = d.date_week
left join signup_completed sc on sc.date = s.date and sc.profile_type = s.profile_type and sc.tier = s.tier
left join onboarded o on o.date = s.date and o.profile_type = s.profile_type and o.tier = s.tier
left join activated a on a.date = s.date and a.profile_type = s.profile_type and a.tier = s.tier
where d.date_week is not null
order by 1 desc ,2 desc
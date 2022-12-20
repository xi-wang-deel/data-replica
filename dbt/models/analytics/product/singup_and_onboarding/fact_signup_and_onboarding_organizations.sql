{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with invoice_data_orgs as (
select
    organization_id,
    min(paid_at) as first_paid_invoice_at
from {{ ref('fact_invoices') }}
where is_paid = true
group by 1
),

signup_and_onboarding_completed_at as (
select
    organization_id,
    max(case when current_step = 'PROFILE_COMPLETED' then current_step_completed_datetime end) as signup_completed_datetime,
    max(case when current_step = 'ONBOARDING_COMPLETED' then current_step_completed_datetime end) as onboarding_completed_datetime,
    datediff(minute,signup_completed_datetime,onboarding_completed_datetime) as minutes_in_onboarding
from {{ ref('dim_signup_and_onboarding_steps_organizations') }}
group by 1
)

select distinct
    dso.organization_id,
    dso.created_date,
    dso.profile_type,
    soc.signup_completed_datetime,
    soc.onboarding_completed_datetime,
    ido.first_paid_invoice_at,
    soc.minutes_in_onboarding,
    case when datediff(minute,ido.first_paid_invoice_at,soc.onboarding_completed_datetime) <= 43200 then true else false end as activated_30days_after_onboarding,
    case when datediff(minute,ido.first_paid_invoice_at,soc.onboarding_completed_datetime) <= 86400 then true else false end as activated_60days_after_onboarding
from {{ ref('dim_signup_and_onboarding_steps_organizations') }} dso
left join signup_and_onboarding_completed_at soc on soc.organization_id = dso.organization_id
left join invoice_data_orgs ido on ido.organization_id = dso.organization_id
order by 1
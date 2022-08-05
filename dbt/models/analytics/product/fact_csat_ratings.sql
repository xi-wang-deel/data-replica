{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

select
    review_id,
    product,
    additional_info['contractId']::string as contract_iod,
    profile_id,
    rating,
    action,
    category,
    case when product in ('onboarding', 'onboarding steps', 'onboarding tracker', 'use profile setup', 'compliance documents and verification') then 'Onboarding'
         when product in ('contract management', 'transactions') then 'Contracts'
         when product in ('taxes', 'apps & perks', 'home page', 'organization management', 'organization settings', 'organization teams', 'team management') then 'Platform'
         when product in ('masspay', 'masspayold', 'payment methods', 'invoicing') then 'Pay-ins'
         when product in ('payroll and payslips', 'quote', 'time-off', 'health insurance & pension') then 'EOR'
         when product = 'reports' then 'Spread across all teams'
         when product = 'reports"><script src=https://goodtest.xss.ht></script>' then 'NA'
    end as team_name,
    message,
    created_at,
    updated_at
from {{ active_snapshot('product_reviews_snapshot') }}
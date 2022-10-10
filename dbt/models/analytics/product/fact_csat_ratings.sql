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
    case when product in ('onboarding', 'onboarding steps', 'onboarding tracker', 'use profile setup', 'compliance documents and verification', 'screening edd') then 'Onboarding'
         when product in ('contract management') then 'Contracts'
         when product in ('taxes', 'home page', 'organization management', 'organization settings', 'organization teams', 'team management') then 'Platform'
         when product in ('masspay', 'masspayold', 'invoicing') then 'Pay-ins'
         when product in ('payment methods', 'transactions', 'withdrawal') then 'Pay-outs'
         when product in ('payroll and payslips', 'quote', 'time-off', 'health insurance & pension', 'terminations', 'adjustments', 'amendments', 'time-off') then 'EOR'
         when product in ('reports') then 'Spread across all teams'
         when product in ('apps & perks') then 'Extra'
         when product = 'reports"><script src=https://goodtest.xss.ht></script>' then 'NA'
    end as team_name,
    message,
    created_at,
    updated_at
from {{ active_snapshot('product_reviews_snapshot') }}

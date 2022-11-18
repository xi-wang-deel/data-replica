{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["hourly", "revenue"],
) }}

select
    contract_id,
    date_month,
    health_fee_usd,
    pension_fee_usd,
    revenue_premium_share_usd,
    premium_usd
from {{ ref('rev_eor_benefit_revenues') }}
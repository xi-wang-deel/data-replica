-- salesforce_referrals.sql

{{ config(
    schema = "salesforce",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with final as (
    select * from {{ ref('stg_salesforce_deel__referrals') }}
)

select * from final

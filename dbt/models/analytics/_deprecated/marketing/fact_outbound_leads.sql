{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    enabled = false
) }}

select * from {{ source('dbt_marketing_analytics', 'fact_outbound_leads') }}

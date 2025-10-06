-- dim_account_enriched.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['salesforce']
) }}

with final as (
    select * from {{ ref('int_account_enriched') }}
)

select * from final

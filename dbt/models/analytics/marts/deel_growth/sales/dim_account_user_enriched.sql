-- dim_account_user_enriched

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['salesforce']
) }}

with final as (
    select * from {{ ref('int_account_user_enriched') }}
)

select * from final

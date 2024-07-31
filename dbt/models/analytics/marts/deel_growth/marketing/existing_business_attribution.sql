-- existing_business_attribution.sql

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['salesforce']
) }}

with final as (
    select *
    from {{ ref('int_existing_business_attribution') }}
)

select *
from final

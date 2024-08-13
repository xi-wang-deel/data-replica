-- salesforce_activities

{{ config(
    schema = 'salesforce',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['salesforce'],
    materialized = 'table',
) }}

with final as (
    select * from {{ ref('int_salesforce_activities') }}
)

select * from final

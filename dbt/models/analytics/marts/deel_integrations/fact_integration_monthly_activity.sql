-- fact_integration_monthly_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_integrations',
    tags = ['hourly']
) }}

with combined as (

    select *
    from {{ ref('int_integration_activities') }}
    union all
    select *
    from {{ ref('int_integration_sync_activities') }}

)

select * from combined

-- fact_deel_it_service_uptake.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select
        -- ids

        -- strings

        -- numerics
        avg_service_uptake,

        -- booleans

        -- dates
        date_month

    from {{ ref('stg_hofy_s3__organization_service_uptake_monthly') }}

)

select * from final

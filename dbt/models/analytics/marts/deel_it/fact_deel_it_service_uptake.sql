-- fact_deel_it_service_uptake.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy']
) }}

with final as (

    select
        -- numerics
        avg_service_uptake,

        -- dates
        date_month

    from {{ ref('stg_hofy_s3__organization_service_uptake_monthly') }}

)

select * from final

-- fact_deel_it_new_user_equip_rate.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select
        -- ids
        unique_key,
        hofy_organization_id,

        -- strings

        -- numerics
        count_employees_added,
        count_first_laptops_issued,
        frac_new_employees_issued_with_laptops,

        -- booleans

        -- dates
        date_month

    from {{ ref('stg_hofy_s3__organization_new_user_equip_rate_monthly') }}

)

select * from final

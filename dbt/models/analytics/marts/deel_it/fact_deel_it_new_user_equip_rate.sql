-- fact_deel_it_new_user_equip_rate.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select
        -- ids
        unique_key, 
        hofy_organization_id,
        employee_id,
        laptop_user_id,

        -- strings
        organization_country_name,
        
        -- numerics
        
        -- booleans
        organization_country_is_core,

        -- dates
        date_day

    from {{ ref('stg_hofy_s3__organization_new_user_equip_rate_daily') }}

)

select * from final

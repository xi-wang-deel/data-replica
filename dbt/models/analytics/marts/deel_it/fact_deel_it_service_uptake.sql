-- fact_deel_it_service_uptake.sql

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
        invoice_entry_id,

        -- strings
        organization_billing_country_code,
        organization_billing_country_name,
        service_category,

        -- numerics
        
        -- booleans
        is_deel_it_organization, 
        
        -- dates
        date_day

    from {{ ref('stg_hofy_s3__organization_service_uptake_daily') }}

)

select * from final

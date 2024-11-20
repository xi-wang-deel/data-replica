-- dim_hris_organization_demographic_config_countries.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with final as (

    select

        hris_organization_demographic_config_country_id,
        hris_organization_demographic_config_id,
        demographic_option_type,
        country_status,
        country_code,
        created_at,
        updated_at

    from {{ ref('int_deel_hr__hris_organization_demographic_config_countries') }}
)

select *
from final

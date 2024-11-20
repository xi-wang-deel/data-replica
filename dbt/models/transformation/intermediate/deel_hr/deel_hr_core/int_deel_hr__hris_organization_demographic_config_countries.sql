-- int_deel_hr__hris_organization_demographic_config_countries.sql

{{ config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        config_countries.hris_organization_demographic_config_country_id,
        configs.hris_organization_demographic_config_id,

        -- Strings
        configs.demographic_option_type,
        config_countries.country_status,
        config_countries.country_code,

        -- Timestamps
        config_countries.created_at,
        config_countries.updated_at

    from {{ ref('stg_deel_hr__hris_organization_demographic_config_countries') }} as config_countries

        inner join {{ ref('stg_deel_hr__hris_organization_demographic_configs') }} as configs
            on config_countries.hris_organization_demographic_config_id = configs.hris_organization_demographic_config_id

)

select *
from final

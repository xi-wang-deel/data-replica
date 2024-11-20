-- stg_deel_hr__hris_organization_demographic_config_countries.sql

{{ config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as hris_organization_demographic_config_country_id,
        hris_organization_demographic_config_id,

        -- Strings
        type as country_status,
        country_code,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'hris_organization_demographic_config_countries') }}

    where _fivetran_deleted = false
)

select *
from final

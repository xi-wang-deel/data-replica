-- int_deel_hr__hris_profile_demographics.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_record_id',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['profiles.hris_profile_id', 'options.demographic_option_type',
        'options.demographic_option_name']) }} as unique_record_id,
        org_configs.hris_organization_demographic_config_id,
        profiles.organization_id,
        profiles.hris_profile_id,
        options.demographic_option_type,
        options.demographic_option_name,
        demographics.other_value,
        demographics.created_at,
        demographics.updated_at

    from {{ ref('stg_deel_public__hris_profiles') }} as profiles
        inner join {{ ref('stg_deel_hr__hris_profile_demographics') }} as demographics
            on profiles.hris_profile_id = demographics.hris_profile_id
        inner join {{ ref('stg_deel_hr__hris_profile_demographic_options') }} as options
            on demographics.hris_profile_demographic_option_id = options.demographic_option_id
        left join {{ ref('stg_deel_hr__hris_organization_demographic_configs') }} as org_configs
            on
                options.demographic_option_type = org_configs.demographic_option_type
                and profiles.organization_id = org_configs.organization_id
)

select *
from final

-- int_deel_hr__hris_profile_demographics.sql

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['profiles.hris_profile_id', 'options.demographic_option_type', 'options.demographic_option_name']) }} as unique_record_id,
        profiles.hris_profile_id,
        profiles.organization_id,
        options.demographic_option_type,
        options.demographic_option_name,
        demographics.other_value,
        demographics.created_at,
        demographics.updated_at

    from {{ ref('stg_deel_public__hris_profiles') }} as profiles
    join {{ ref('stg_deel_hr__hris_profile_demographics') }} as demographics
        on profiles.hris_profile_id = demographics.hris_profile_id
    join {{ ref('stg_deel_hr__hris_profile_demographic_options') }} as options
        on demographics.demographic_option_id = options.demographic_option_id
),

select *
from final

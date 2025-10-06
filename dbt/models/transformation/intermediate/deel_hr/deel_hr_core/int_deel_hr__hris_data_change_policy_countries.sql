-- int_deel_hr__hris_data_change_policy_countries.sql

{{ config(
    materialized = 'table',
    unique_key = 'data_change_policy_field_country_id',
    schema = 'deel_hr',
    tags = ['daily']
) }}

with final as (

    select
        hdcp.data_change_policy_id,
        enabled_countries.value::string as country_code,
        'enabled' as country_status,
        replace(policy_field.value::string, 'personal.', '') as data_change_policy_field

    from
        {{ ref('stg_deel_hr__hris_data_change_policies') }} as hdcp,
        table(flatten(input => data_change_policy_fields)) as policy_field,
        table(flatten(input => enabled_countries)) as enabled_countries

    where
        modified_by_profile_id is not null
        or not is_default_data_change_policy

    union

    select
        hdcp.data_change_policy_id,
        disabled_countries.value::string as country_code,
        'disabled' as country_status,
        replace(policy_field.value::string, 'personal.', '') as data_change_policy_field

    from
        {{ ref('stg_deel_hr__hris_data_change_policies') }} as hdcp,
        table(flatten(input => data_change_policy_fields)) as policy_field,
        table(flatten(input => disabled_countries)) as disabled_countries

    where
        modified_by_profile_id is not null
        or not is_default_data_change_policy

)

select

    {{ dbt_utils.generate_surrogate_key(['data_change_policy_id', 'data_change_policy_field', 'country_code']) }}
        as data_change_policy_field_country_id,
    {{ dbt_utils.generate_surrogate_key(['data_change_policy_id', 'data_change_policy_field']) }}
        as data_change_policy_field_id,
    country_code,
    country_status

from final

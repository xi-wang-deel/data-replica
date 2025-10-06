-- int_deel_hr_hris_data_change_policies.sql

{{ config(
    materialized = 'table',
    unique_key = 'data_change_policy_field_id',
    schema = 'deel_hr',
    tags = ['daily']
) }}

with final as (

    select
        hdcp.data_change_policy_id,
        hdcp.created_by_profile_id,
        hdcp.modified_by_profile_id,
        hdcp.approval_policy_id,
        hdcp.organization_id,
        hdcp.is_enabled_worldwide,
        hdcp.is_default_data_change_policy,
        hdcp.data_change_policy_name,
        hdcp.data_change_policy_description,
        hdcp.created_at,
        hdcp.updated_at,
        replace(field.value::string, 'personal.', '') as data_change_policy_field

    from {{ ref('stg_deel_hr__hris_data_change_policies') }} as hdcp,
        table(flatten(input => data_change_policy_fields)) as field
    where
        modified_by_profile_id is not null
        or not is_default_data_change_policy

)

select
    {{ dbt_utils.generate_surrogate_key(['data_change_policy_id', 'data_change_policy_field']) }}
        as data_change_policy_field_id,
    *
from final

-- dim_hris_data_change_policies.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['daily']
) }}


with final as (

    select
        data_change_policy_field_id,
        data_change_policy_id,
        created_by_profile_id,
        modified_by_profile_id,
        approval_policy_id,
        organization_id,
        is_enabled_worldwide,
        is_default_data_change_policy,
        data_change_policy_name,
        data_change_policy_description,
        created_at,
        updated_at,
        data_change_policy_field

    from {{ ref('int_deel_hr__hris_data_change_policies') }}

)

select *
from final

-- deel_hr_custom_field_usage.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'hourly']
    )
}}

with final as (
    select
        deel_hr_custom_usage_id,
        custom_field_id,
        team_id,
        field_placement,
        hris_profile_id,
        profile_id,
        organization_id,
        contract_id,
        type,
        country_code,
        worker_type,
        field_name,
        field_type,
        default_value,
        provided_by_client_or_worker,
        is_required,
        is_enabled,
        is_sensitive,
        only_for_worker_types,
        group_permission_set,
        data_change_approval_policy_id,
        field_value,
        value_created_at,
        is_country_specific_field,
        custom_field_worker_hris_profile_id,
        custom_field_created_at,
        custom_field_updated_at,
        custom_field_deleted_at
    from {{ ref('int_deel_hr_custom_field_usage') }}
)

select *
from final

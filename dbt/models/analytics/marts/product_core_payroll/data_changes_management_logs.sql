-- data_changes_management_logs.sql

{{
  config(
    materialized = 'table',
    unique_key = 'change_log_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core_payroll',
    tags = ['daily']
  )
}}

with change_log as (
    select *
    from {{ ref('int_change_log_data_points_joined') }}
),

final as (
    select
        -- IDs
        change_log_id,
        audit_id,
        legal_entity_id,
        pkey,
        employee_contract_oid,
        data_point_id,
        sync_user_id,

        -- Strings
        legal_entity_name,
        employment_country_code,
        old_value,
        new_value,
        status,
        data_point_name,

        -- Numerics
        -- Booleans
        is_checked_by_prm,
        is_important,
        iff(sync_user_id = '-54322', true, false) as is_integrated_api,

        -- Dates
        -- Timestamps
        created_at,
        audit_clk_at,
        updated_at,
        last_checked_at

        -- Semi-structured data
    from change_log
)

select *
from final
-- data_changes_management_logs.sql

{{
  config(
    materialized = 'table',
    unique_key = 'change_log_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
  )
}}

with change_log as (
    select *
    from {{ ref('stg_deel_payroll_change_logs__change_log') }}
),

data_points as (
    select
        data_point_id,
        schema_name,
        table_name,
        data_point_name
    from {{ ref('stg_deel_payroll_change_logs__data_points') }}
),


final as (
    select
        -- IDs
        change_log.change_log_id,
        change_log.legal_entity_id,
        change_log.employee_contract_oid,
        change_log.data_point_id,
        change_log.sync_user_id,

        -- Strings
        change_log.legal_entity_name,
        change_log.employment_country_code,
        change_log.status,
        data_points.schema_name,
        data_points.table_name as data_changed_in_table,
        data_points.data_point_name,
        data_points.schema_name || '.' || data_points.table_name || '.' || data_points.data_point_name as data_point_full_path,
        veh.vendor,
        change_log.old_value,
        change_log.new_value,
        change_log.employee_legal_name,

        -- Numerics
        -- Booleans
        change_log.is_checked_by_prm,
        change_log.is_important,
        change_log.is_integrated_api,

        -- Dates
        -- Timestamps
        change_log.created_at,
        change_log.audit_clk_at,
        coalesce(change_log.sync_updated_at, change_log.updated_at) as synced_at,
        change_log.effective_at

        -- Semi-structured data


    from change_log
        inner join data_points
            on change_log.data_point_id = data_points.data_point_id
        left join {{ ref('int_vendor_entities_history') }} as veh
            on
                change_log.legal_entity_id = veh.legal_entity_id
                and veh.entity_vendor_order_desc = 1
)

select *
from final

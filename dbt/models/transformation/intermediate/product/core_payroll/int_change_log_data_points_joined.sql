-- int_change_log_data_points_joined.sql

{{
  config(
    materialized = 'table',
    unique_key = 'change_log_id',
    schema = 'product',
    tags = ['daily']
  )
}}

with change_log as (
    select *
    from {{ ref('stg_deel_payroll_change_logs__change_log') }}
),

data_points as (
    select *
    from {{ ref('stg_deel_payroll_change_logs__data_points') }}
),

final as (
    select
        -- IDs
        change_log.change_log_id,
        change_log.audit_id,
        change_log.legal_entity_id,
        change_log.pkey,
        change_log.employee_contract_oid,
        change_log.data_point_id,
        change_log.sync_user_id,

        -- Strings
        change_log.legal_entity_name,
        change_log.employment_country_code,
        change_log.old_value,
        change_log.new_value,
        change_log.status,
        data_points.data_point_name,

        -- Numerics
        -- Booleans
        change_log.is_checked_by_prm,
        change_log.is_important,

        -- Dates
        -- Timestamps
        change_log.created_at,
        change_log.audit_clk_at,
        change_log.updated_at,
        change_log.last_checked_at

        -- Semi-structured data

    from change_log
    left join data_points
        on change_log.data_point_id = data_points.data_point_id
)

select *
from final

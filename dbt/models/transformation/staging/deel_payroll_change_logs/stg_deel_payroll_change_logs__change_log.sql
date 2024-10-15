-- stg_deel_payroll_change_logs__change_log.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_payroll_change_logs',
    tags = ['daily']
  )
}}

-- to get the timestamp of the last time the change was checked by a PRM
with checked_changes as (
    select
        id,
        max(updated_at) as last_checked_at
    from {{ ref('deel_payroll_change_logs__change_log_snapshot') }}
    where is_checked_by_prm = true
    group by 1
),

final as (
    select
        -- IDs
        s.id as change_log_id,
        s.legal_entity_id,
        s.employee_contract_oid,
        s.data_point_id,
        s.sync_user_id,

        -- Strings
        s.legal_entity_name,
        s.country as employment_country_code,
        s.status,

        -- Numerics
        -- Booleans
        s.is_checked_by_prm,
        s.is_important,
        iff(s.sync_user_id = '-54322', true, false) as is_integrated_api,

        -- Dates
        -- Timestamps
        s.created_at,
        s.audit_timestamp_clk as audit_clk_at,
        s.updated_at,
        s.sync_updated_at,
        checked_changes.last_checked_at

        -- Semi-structured data

    from {{ source('deel_payroll_change_logs', 'change_log') }} as s
        left join checked_changes
            on s.id = checked_changes.id
    where
        s._fivetran_deleted = false
        and {{ filter_out_test_entity_id('legal_entity_id') }}

)

select *
from final

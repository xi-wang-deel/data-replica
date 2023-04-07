{{
  config(
    materialized = 'view',
    schema = 'deel_payroll_change_logs',
    tags = ['hourly']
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
        snapshot.id as change_log_id,
        snapshot.legal_entity_id,
        snapshot.pkey,
        snapshot.employee_contract_oid,
        snapshot.data_point_id,

        -- Strings
        snapshot.legal_entity_name,
        snapshot.country as employment_country_code,

        -- Numerics
        -- Booleans
        snapshot.is_checked_by_prm,

        -- Dates
        -- Timestamps
        snapshot.created_at,
        checked_changes.last_checked_at

        -- Semi-structured data

    from {{ active_snapshot('deel_payroll_change_logs__change_log_snapshot') }} snapshot
    left join checked_changes
        on snapshot.id = checked_changes.id
)

select *
from final

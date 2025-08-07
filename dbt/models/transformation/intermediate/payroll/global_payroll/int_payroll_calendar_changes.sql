-- int_payroll_calendar_changes.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with calendar_changes as (
    select *
    from {{ ref('stg_deel_public__payroll_calendar_changes') }}
),

calendar_changes_with_flag as (
    select
        *,
        case
            when version = max(version) over (
                partition by payroll_calendar_change_request_id
            ) then 1
            else 0
        end as is_latest_version
    from calendar_changes
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['c.payroll_calendar_change_id', 'f.key']) }} as unique_key,
        c.payroll_calendar_change_id,
        c.payroll_calendar_change_request_id,
        c.organization_id,
        c.legal_entity_id,
        c.payroll_calendar_id,
        c.reviewed_by_user_id,

        -- Strings
        c.change_status,
        f.key as changed_field,
        c.reason,

        -- Numerics
        c.version,

        -- Booleans
        c.is_latest_version,

        -- Timestamps
        f.value:newValue::string as new_value,
        f.value:oldValue::string as old_value,
        c.reviewed_at,
        c.created_at,
        c.updated_at

    from calendar_changes_with_flag as c,
        lateral flatten(input => parse_json(c.difference)) as f
)

select *
from final

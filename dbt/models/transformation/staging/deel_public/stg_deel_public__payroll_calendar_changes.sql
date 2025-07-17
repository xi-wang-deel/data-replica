-- stg_deel_public__payroll_calendar_changes.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payroll_calendar_change_id,
        change_request_id as payroll_calendar_change_request_id,
        organization_id,
        legal_entity_id,
        payroll_calendar_id,
        reviewed_by as reviewed_by_user_id,

        -- Strings
        status as change_status,
        reason,

        -- Numerics
        version,

        -- Timestamps
        reviewed_at,
        created_at,
        updated_at,

        -- Semi-structured data
        difference

    from {{ source('deel_public', 'payroll_calendar_changes') }}
    where _fivetran_deleted = false
)

select *
from final

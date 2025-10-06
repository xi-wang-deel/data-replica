-- stg_deel_public__payroll_calendar_change_requests.sql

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
        id as payroll_calendar_change_request_id,
        organization_id,
        legal_entity_id,
        payroll_settings_id,
        requested_by as requested_by_user_id,

        -- Strings
        status as request_review_status,

        -- Numerics
        version,
        tax_year,

        -- Booleans
        is_super_user,

        -- Dates

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'payroll_calendar_change_requests') }}
    where _fivetran_deleted = false
)

select *
from final

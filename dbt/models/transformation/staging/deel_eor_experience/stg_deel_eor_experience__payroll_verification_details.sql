{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

select
    -- IDs
    id as payroll_verification_detail_id,
    reviewed_by_user_id as verified_by_user_id,

    -- Strings
    escalation_description,
    escalation_reason,
    zendesk_ticket_link,

    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps
    reviewed_at as verified_at

    -- Semi-structured data

from {{ current_snapshot('deel_eor_experience__payroll_verification_details_snapshot') }}

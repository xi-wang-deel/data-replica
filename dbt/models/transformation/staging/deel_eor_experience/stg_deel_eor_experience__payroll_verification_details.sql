-- stg_deel_eor_experience__payroll_verification_details.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payroll_verification_detail_id,
        reviewed_by_user_id as verified_by_user_id,
        adjustment_request_id,

        -- Strings
        -- removed from source
        null::varchar as escalation_description,
        null::varchar as escalation_reason,
        zendesk_ticket_link,
        reason,
        description,
        status,
        -- Numerics

        -- Booleans
        reviewed_by_ai,
        -- Dates

        -- Timestamps
        reviewed_at::timestamp_ntz as verified_at

        -- Semi-structured data

    from {{ source('deel_eor_experience_stream', 'payroll_verification_details') }}
    where "_meta/op" != 'd'
)

select *
from final

-- stg_deel_adjustments__payroll_verification_details

{{
  config(
    materialized = 'view',
    schema = 'deel_adjustments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payroll_verification_detail_id,
        adjustment_id,
        reviewed_user_id,
        previous_adjustment_category_id,
        -- Strings
        status,
        zendesk_ticket_link,
        reason,
        description,
        -- Numerics
        -- Booleans
        reviewed_by_ai as is_reviewed_by_ai,
        -- Dates
        -- Timestamps
        reviewed_at::timestamp_tz as reviewed_at
    -- Semi-structured data
    from
        {{ source('deel_adjustments_stream', 'payroll_verification_details') }}
    where "_meta/op" != 'd'
)

select *
from final

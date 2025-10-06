-- stg_deel_mobility_stream__vendor_cases

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility_stream',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as vendor_case_id,

        -- IDs
        organization_id,
        case_id,
        process_ids,
        vendor_id,

        -- Strings
        "_meta/op" as meta,
        rejection_reason,
        sla_notification_status,
        rejection_details,
        note,
        status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at,

        -- Semi-structured data
        flow_document,

        -- Other
        expected_completion_date,
        flow_published_at,
        created_at,
        updated_at

    from {{ source('deel_mobility_stream', 'vendor_cases') }}
)

select *
from final

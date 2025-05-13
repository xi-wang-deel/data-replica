-- stg_deel_time_tracking_stream__shifts

{{
  config(
    materialized = 'view',
    schema = 'deel_time_tracking_stream',
    tags = ['ddd_source', 'estuary_staging'],
    enabled = false,
  )
}}

with final as (
    select
        -- Primary Key
        id as shift_id,

        -- IDs
        public_id,
        work_assignment_id,
        contract_id,
        hourly_report_id,
        approval_request_id,

        -- Strings
        "_meta/op" as meta_op,
        description,
        edit_reason,
        submit_type,
        status,
        shift_type,

        -- Numerics
        total_hours,
        total_break,
        created_by,
        calculated_payment,
        total_worked_hours,

        -- Booleans
        is_half_day,

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        approval_due_date,
        day,
        updated_at,
        "start" as shift_start,
        end as shift_end,
        flow_published_at,
        created_at

    from {{ source('deel_time_tracking_stream', 'shifts_live') }}
    where "_meta/op" != 'd'
)

select *
from final

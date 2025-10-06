-- stg_deel_hr_suite__review_cycle_reports

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as review_cycle_report_id,

        -- IDs
        review_cycle_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        failed_at::timestamp_tz as failed_at,
        created_at::timestamp_tz as created_at,
        generation_started_at::timestamp_tz as generation_started_at,
        updated_at::timestamp_tz as updated_at,
        generated_at::timestamp_tz as generated_at,
        requested_at::timestamp_tz as requested_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'review_cycle_reports') }}
    where "_meta/op" != 'd'
)

select *
from final

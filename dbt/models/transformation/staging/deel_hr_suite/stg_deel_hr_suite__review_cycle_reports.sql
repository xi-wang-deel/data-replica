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
        _fivetran_synced,
        failed_at,
        created_at,
        generation_started_at,
        updated_at,
        generated_at,
        requested_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'review_cycle_reports') }}
    where _fivetran_deleted = false
)

select *
from final

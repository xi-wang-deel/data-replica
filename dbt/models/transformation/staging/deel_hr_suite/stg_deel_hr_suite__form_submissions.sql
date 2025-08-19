-- stg_deel_hr_suite__form_submissions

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
        id as form_submission_id,

        -- IDs
        hris_organization_user_id,
        form_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at,
        submitted_at::timestamp_tz as submitted_at,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'form_submissions') }}
    where "_meta/op" != 'd'
)

select *
from final

-- stg_deel_hr_suite__form_submission_scopes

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
        id as form_submission_scope_id,

        -- IDs
        form_submission_id,
        scopeable_id,

        -- Strings
        scopeable_type_slug,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'form_submission_scopes') }}
    where "_meta/op" != 'd'
)

select *
from final

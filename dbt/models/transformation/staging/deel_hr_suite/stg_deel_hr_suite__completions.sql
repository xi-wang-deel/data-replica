-- stg_deel_hr_suite__completions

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
        id as completion_id,

        -- IDs
        completable_id,
        completion_by_hris_organization_user_id,
        forced_completion_by_hris_organization_user_id,

        -- Strings
        completable_type_slug,

        -- Numerics
        percentage::number as percentage,

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'completions') }}
    where "_meta/op" != 'd'
)

select *
from final

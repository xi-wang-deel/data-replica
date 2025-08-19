-- stg_deel_hr_suite__answer_scopes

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
        id as answer_scope_id,

        -- IDs
        answer_id,
        scopeable_id,


        -- Strings
        scopeable_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'answer_scopes') }}
    where "_meta/op" != 'd'
)

select *
from final

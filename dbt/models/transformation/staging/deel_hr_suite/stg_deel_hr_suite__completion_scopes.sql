-- stg_deel_hr_suite__completion_scopes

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
        id as completion_scopes_id,
        -- IDs
        completion_id,
        scopeable_id,

        -- Strings
        scopeable_type_slug,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'completion_scopes') }}
    where "_meta/op" != 'd'
)

select *
from final

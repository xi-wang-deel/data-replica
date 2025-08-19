-- stg_deel_hr_suite__role_card_competencies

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
        id as role_card_competency_id,

        -- IDs
        competency_id,
        role_card_id,

        -- Strings

        -- Numerics
        position,

        -- Booleans

        -- Dates

        -- Timestamps
        deleted_at::timestamp_tz as deleted_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'role_card_competencies') }}
    where "_meta/op" != 'd'
)

select *
from final

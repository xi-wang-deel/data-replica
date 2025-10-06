-- stg_deel_hr_suite__competency_category_competencies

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
        id as competency_category_competency_id,
        -- IDs
        taggable_id,
        competency_category_id,

        -- Strings
        taggable_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'competency_category_competencies') }}
    where "_meta/op" != 'd'
)

select *
from final

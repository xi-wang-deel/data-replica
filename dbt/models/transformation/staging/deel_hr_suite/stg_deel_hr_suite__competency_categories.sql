-- stg_deel_hr_suite__competency_categories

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
        id as competency_category_id,
        -- IDs
        created_by_hris_organization_user_id,
        color_theme_id,
        organization_id,

        -- Strings
        title,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'competency_categories') }}
    where "_meta/op" != 'd'
)

select *
from final

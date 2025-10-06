-- stg_deel_hr_suite__certificates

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
        id as certificates_id,
        -- IDs
        organization_id,
        validity_period_value,
        validity_period_unit,
        updated_by_hris_organization_user_id,
        created_by_hris_organization_user_id,
        marked_as_deleted_by_hris_organization_user_id,

        -- Strings
        description,
        text_color,
        background_color,
        issuing_authority,
        custom_category,
        title,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        archived_at::timestamp_tz as archived_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        published_at::timestamp_tz as published_at,
        marked_as_deleted_at::timestamp_tz as marked_as_deleted_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'certificates') }}
    where "_meta/op" != 'd'
)

select *
from final

-- stg_deel_hr_suite__learning_resources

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
        id as learning_resources_id,
        -- IDs
        id_from_provider,
        added_by_hris_organization_user_id,
        provider_id,
        organization_id,
        is_paid,

        -- Strings
        url,
        affiliated_url,
        source,
        description,
        learning_resource_type_slug,
        title,
        media_type_slug,
        image_url,
        visibility_slug,

        -- Numerics
        duration_in_minutes,

        -- Booleans
        should_be_shown_in_library,
        is_url_not_fetchable,
        should_use_reader_view,

        -- Dates

        -- Timestamps
        info_last_fetched_at::timestamp_tz as info_last_fetched_at,
        published_at::timestamp_tz as published_at,
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'learning_resources') }}
    where "_meta/op" != 'd'
)

select *
from final

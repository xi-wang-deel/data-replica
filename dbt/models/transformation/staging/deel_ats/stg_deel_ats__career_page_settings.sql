-- stg_deel_ats__career_page_settings

{{
  config(
    materialized = 'view',
    schema = 'deel_ats',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as career_page_settings_id,
        -- IDs
        organization_id,

        -- Strings
        dark_mode_logo_url,
        dark_mode_color_primary_hexcode,
        description,
        preferred_organization_name,
        light_mode_color_primary_hexcode,
        light_mode_logo_url,
        url_slug,
        title,

        -- Numerics

        -- Booleans
        should_show_job_filters,
        should_show_logo,
        is_primary,

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        null::timestamp_tz as deactivated_at,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats_stream', 'career_page_settings') }}
    where "_meta/op" != 'd'
)

select *
from final

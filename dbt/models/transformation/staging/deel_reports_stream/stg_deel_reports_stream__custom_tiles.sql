-- stg_deel_reports_stream__custom_tiles

{{
  config(
    materialized = 'view',
    schema = 'deel_reports_stream',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as custom_tile_id,

        -- IDs
        profile_id,
        organization_id,

        -- Strings
        description,
        "_meta/op" as meta_op,
        content,
        active_type,
        data_model,
        name,

        -- Numerics

        -- Booleans
        is_favorite,

        -- Dates

        -- Timestamps
        _record_merged_at,

        -- Semi-structured data
        filters,
        chart_meta,
        table_meta,
        flow_document,

        -- Other
        created_at,
        flow_published_at,
        deleted_at,
        updated_at

    from {{ source('deel_reports_stream', 'custom_tiles') }}
    where "_meta/op" != 'd'
)

select *
from final

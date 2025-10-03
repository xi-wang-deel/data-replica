-- stg_deel_reports_stream__dashboard_tiles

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
        {{ dbt_utils.generate_surrogate_key(['dashboard_id', 'tile_id']) }} as unique_key,

        -- IDs
        dashboard_id,
        tile_id,
        organization_id,

        -- Strings
        active_type,
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at,

        -- Semi-structured data
        meta,
        flow_document,
        layout,

        -- Other
        deleted_at,
        updated_at,
        flow_published_at,
        created_at

    from {{ source('deel_reports_stream', 'dashboard_tiles') }}
    where "_meta/op" != 'd'
)

select *
from final

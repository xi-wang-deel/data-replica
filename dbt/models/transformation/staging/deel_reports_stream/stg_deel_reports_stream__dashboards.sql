-- stg_deel_reports_stream__dashboards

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
        id as dashboard_id,

        -- IDs
        organization_id,
        profile_id,

        -- Strings
        description,
        name,
        color,
        "_meta/op" as meta_op,
        icon,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at,

        -- Semi-structured data
        flow_document,

        -- Other
        deleted_at,
        created_at,
        flow_published_at,
        updated_at

    from {{ source('deel_reports_stream', 'dashboards') }}
    where "_meta/op" != 'd'
)

select *
from final

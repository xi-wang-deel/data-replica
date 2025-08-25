-- stg_deel_adjustments__adjustment_ocr_issues

{{
  config(
    materialized = 'view',
    schema = 'deel_adjustments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as adjustment_ocr_issue_id,
        -- IDs
        adjustment_id,

        -- Strings
        "issue" as issue,

        -- Numerics

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        flow_published_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_adjustments_stream', 'adjustment_ocr_issues') }}
    where "_meta/op" != 'd'
)

select *
from final

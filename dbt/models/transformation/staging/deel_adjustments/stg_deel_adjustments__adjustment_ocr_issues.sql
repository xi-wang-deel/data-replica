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
        issue,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_adjustments', 'adjustment_ocr_issues') }}
    where _fivetran_deleted = false
)

select *
from final

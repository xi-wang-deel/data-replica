-- stg_deel_adjustments__adjustment_ocr_results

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
        id as adjustment_ocr_result_id,

        -- IDs
        attachment_id,

        -- Strings
        key as ocr_result_key,
        value as ocr_result,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_adjustments', 'ocr_results') }}
    where _fivetran_deleted = false
)

select *
from final

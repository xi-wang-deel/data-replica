--adjustments_ocr_results.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        adjustment_ocr_result_id,

        -- IDs
        attachment_id,

        -- Strings
        ocr_result_key,
        ocr_result,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_adjustments__adjustment_ocr_results') }}
)

select *
from final

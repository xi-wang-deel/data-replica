-- stg_deel_adjustments__ai_verify_adjustment_histories

{{
  config(
    materialized = 'view',
    schema = 'deel_adjustments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDS
        id as attachment_id,
        adjustment_id,
        organization_id,
        -- Strings
        result,
        ai_server_response,
        category_regulation,
        review_method,
        review_failure_reason,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        reviewed_at
        -- Semi-structured data

    from
        {{ source('deel_adjustments', 'ai_verify_adjustment_histories') }}
    where _fivetran_deleted = false
)

select *
from final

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
        coalesce(parse_json(ai_server_response), ai_server_response::variant) as ai_server_response,
        coalesce(parse_json(category_regulation), category_regulation::variant) as category_regulation,
        review_method,
        review_failure_reason,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        reviewed_at::timestamp_tz as reviewed_at
        -- Semi-structured data

    from
        {{ source('deel_adjustments_stream', 'ai_verify_adjustment_histories') }}
    where "_meta/op" != 'd'
)

select *
from final

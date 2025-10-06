-- adjustments_ai_verify_adjustment_histories.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDS
        attachment_id,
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
        {{ ref('stg_deel_adjustments__ai_verify_adjustment_histories') }}
)

select *
from final

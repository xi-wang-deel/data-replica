-- fact_bts_payment_requests.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['payments', 'hourly', 'transform']
) }}

with final as (
    select
        -- IDs
        bts_request_id,
        uuid,

        -- Strings
        bts_currency,
        bts_status,
        bts_purpose,

        -- Numerics
        bts_amount,

        -- Booleans

        -- Dates

        -- Timestamps
        bts_request_created_at,
        bts_request_updated_at

        -- Semi-structured data
    from
        {{ ref('stg_deel_bts__payment_requests') }}
)

select *
from final

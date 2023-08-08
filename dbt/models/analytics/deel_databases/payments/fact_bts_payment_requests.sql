-- fact_bts_payment_requests.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['payments', 'hourly', 'transform']
) }}

with final as (
    select
        bts_request_id,
        uuid,
        bts_currency,
        bts_status,
        bts_purpose,
        bts_amount,
        bts_request_created_at,
        bts_request_updated_at
    from
        {{ ref('stg_deel_bts__payment_requests') }}
)

select *
from final

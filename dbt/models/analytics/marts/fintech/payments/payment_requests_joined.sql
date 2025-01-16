-- payment_requests_joined.sql

{{
    config(
        materialized = "table",
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = "payments",
        tags = ["payments", "hourly", "transform"]
    )
}}

with

fact_payments_requests as (
    select
        request_created_at,
        request_updated_at,
        request_id,
        external_id,
        amount,
        employment_country,
        product,
        status,
        payout_type,
        payer
    from {{ ref('fact_payment_requests') }}
),

fact_bts_payments_requests as (
    select
        bts_request_created_at,
        bts_request_updated_at,
        bts_request_id,
        uuid,
        bts_amount,
        bts_currency,
        bts_purpose,
        bts_status
    from {{ ref('fact_bts_payment_requests') }}
),

payment_requests_joined as (
    select
        -- IDs
        fpr.request_id,
        fpr.external_id,
        fbpr.bts_request_id,
        fbpr.uuid,

        -- Strings
        fpr.employment_country,
        fpr.product,
        fpr.status,
        fbpr.bts_currency,
        fbpr.bts_purpose,
        fbpr.bts_status,
        fpr.payout_type,
        fpr.payer,

        -- Numerics
        fpr.amount,
        fbpr.bts_amount,

        -- Booleans

        -- Dates

        -- Timestamps
        fpr.request_created_at,
        fpr.request_updated_at,
        fbpr.bts_request_created_at,
        fbpr.bts_request_updated_at

        -- Semi-structured data
    from fact_payments_requests as fpr
        left join fact_bts_payments_requests as fbpr
            on fpr.external_id = fbpr.uuid
)

select * from payment_requests_joined

-- int_client_balance_transactions.sql

{{
  config(
    materialized = 'table',
    unique_key = 'client_balance_transaction_id',
    schema = 'payments',
    tags = ['hourly']
  )
}}

with client_balance_transactions as (
    select *
    from {{ ref('stg_deel_public__client_balance_transactions') }}
),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

final as (
    select
        -- IDs
        cbt.client_balance_transaction_id,
        cbt.organization_id,
        cbt.item_id,

        -- Strings
        cbt.client_balance_transaction_oid,
        cbt.idempotency_key,
        cbt.currency,
        cbt.type,

        -- Numerics
        cbt.amount,
        div0null(cbt.amount, c.fx_rate) as amount_usd,

        -- Booleans

        -- Dates

        -- Timestamps
        cbt.created_at,
        cbt.cancelled_at

        -- Semi-structured data
    from client_balance_transactions as cbt
    left join conversion as c
        on cbt.created_at::date = c.conversion_date
        and cbt.currency = c.to_currency
)

select * from final

-- stg_deel_treasury__fx_orders.sql

{{
  config(
    materialized = "table",
    unique_key = "fx_orders_id",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["hourly"]
  )
}}

with final as (
    select
        -- IDs
        fx.fx_orders_id,
        fx.approver_id,
        fx.compensating_order_id,
        fx.creator_id,
        dest_cur.code as destination_currency_code,
        fx.destination_financial_account_id,
        fx.destination_transaction_id,
        fx.fee_currency_id,
        fx.invoice_id,
        fx.payment_id,
        fx.source_currency_id,
        sour_cur.code as source_currency_code,
        fx.source_financial_account_id,
        fx.source_transaction_id,
        fx.withdrawal_id,

        -- Strings
        fx.country,
        fx.creator_type,
        fx.kind,
        fx.product,
        fx.region,
        fx.status,
        fx.trading_platform,

        -- Numerics
        fx.destination_amount,
        fx.exchange_rate,
        fx.fee_amount,
        fx.fixer_rate,
        fx.fixer_source_amount,
        fx.source_amount,

        -- Booleans
        -- Dates
        fx.created_at,
        fx.cycle,
        fx.trade_date,
        fx.value_date

        -- Timestamps
        -- Semi-structured data

    from
        {{ ref('stg_deel_treasury__fx_orders') }} as fx
        left join {{ ref('stg_deel_treasury__currencies') }} as dest_cur
            on fx.destination_currency_id = dest_cur.currency_id
        left join {{ ref('stg_deel_treasury__currencies') }} as sour_cur
            on fx.source_currency_id = sour_cur.currency_id
)

select *
from final

-- stg_deel_treasury__fx_orders.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as fx_orders_id,
        approverid as approver_id,
        compensating_order_id,
        creatorid as creator_id,
        destinationcurrencyid as destination_currency_id,
        destinationfinancialaccountid as destination_financial_account_id,
        destinationtransactionid as destination_transaction_id,
        feecurrencyid as fee_currency_id,
        invoice_id,
        payment_id,
        sourcecurrencyid as source_currency_id,
        sourcefinancialaccountid as source_financial_account_id,
        sourcetransactionid as source_transaction_id,
        withdrawal_id,

        -- Strings
        country,
        creatortype as creator_type,
        kind,
        product,
        region,
        status,
        tradingplatform as trading_platform,
        parse_json(executetraderesult)[0]:tradingSide::string as trading_side,

        -- Numerics
        destinationamount as destination_amount,
        exchangerate as exchange_rate,
        feeamount as fee_amount,
        fixerrate as fixer_rate,
        fixersourceamount as fixer_source_amount,
        sourceamount as source_amount,

        -- Booleans
        -- Dates
        createdat as created_at,
        cycle,
        tradedate as trade_date,
        valuedate as value_date,

        -- Timestamps
        -- Semi-structured data
        executetraderesult as execute_trade_result,
        quotes

    from
        {{ source('deel_treasury', 'fx_orders') }}
    where
        not _fivetran_deleted
        and deletedat is null
)

select * from final

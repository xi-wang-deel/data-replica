{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['postgres_rds_dimensions', 'transform', 'quicksync']
) }}


select
    -- IDs
    tft.financial_transaction_id,
    tft.financial_account_id,
    tft.reconciliation_id,
    tft.provider_ref,
    tft.account_no,
    -- Strings
    tft.currency,
    tft.creator_type,
    tu.email as creator_email,
    tft.description,
    tft.provider,
    tft.direction,
    tft.counter_party_currency,
    replace(tft.data:amount_details:taxes:currency, '"', '') as provider_tax_fee_currency,
    -- Numerics
    tft.amount,
    tft.usd_amount,
    tft.fee,
    tft.tax_fee,
    tft.market_fx_rate,
    tft.data:amount_details:taxes:total::float as provider_tax_fee,
    tft.counter_party_amount,
    tft.data:exchange_rate_official::float as provider_official_fx_rate,
    tft.data:exchange_rate::float as provider_fx_rate,
    tft.provider_rate,
    -- Booleans
    iff(row_number() over (partition by tft.financial_account_id order by tft.created_at desc) = 1, true, false) as is_last_transaction_per_financial_account,
    -- Dates

    -- Timestamps
    tft.created_at,
    tft.deleted_at,
    tft._fivetran_synced as uploaded_at
    -- Semi-structured data

from {{ ref('stg_deel_treasury__financial_transactions') }} tft
    left join {{ ref('stg_deel_treasury__users') }} tu
        on tu.user_id = tft.creator_id

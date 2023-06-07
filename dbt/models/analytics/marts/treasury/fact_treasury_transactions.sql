{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select 
    tft.financial_transaction_id,
    tft.financial_account_id,
    --tft.external_financial_account_id,
    tft.reconciliation_id,
    tft.created_at,
    tft.deleted_at,
    tft.amount,
    tft.currency,
    tft.creator_type,
    tu.email as creator_email,
    tft.description,
    tft.provider_ref,
    tft.provider,
    tft.account_no,
    tft.direction,
    tft.usd_amount,
    --tft.attachments,
    --tft.explanation,
    tft.counter_party_currency,
    tft.counter_party_amount,
    tft.fee,
    tft.tax_fee,
    tft.market_fx_rate,
    tft.data:amount_details:taxes:total::float as provider_tax_fee,
    replace(tft.data:amount_details:taxes:currency, '"', '') as provider_tax_fee_currency,
    tft.data:exchange_rate_official::float as provider_official_fx_rate,
    tft.data:exchange_rate::float as provider_fx_rate,
    tft.provider_rate,
    iff(row_number() over (partition by tft.financial_account_id order by tft.created_at desc) = 1, true, false) as is_last_transaction_per_financial_account,
    tft._fivetran_synced as uploaded_at

from {{ active_snapshot('treasury_financial_transactions_snapshot') }} tft
    left join {{ active_snapshot('treasury_users_snapshot') }} tu
        on tu.user_id = tft.creator_id

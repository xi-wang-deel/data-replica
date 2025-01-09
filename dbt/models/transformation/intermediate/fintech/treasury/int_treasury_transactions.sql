-- int_treasury_transactions

{{ config(
    materialized = 'table',
    unique_key = 'financial_transaction_id',
    schema = 'fintech',
    tags = ['quicksync']
) }}

with transactions as (
    select
        tft.financial_transaction_id,
        tft.financial_account_id,
        tft.reconciliation_id,
        tft.provider_ref,
        tft.account_no,
        tft.currency,
        tft.creator_type,
        tu.email as creator_email,
        tft.description,
        tft.provider,
        tft.connectivity_type,
        tft.direction,
        tft.counter_party_currency,
        tft.provider_tax_fee_currency,
        tft.amount,
        tft.usd_amount,
        tft.fee,
        tft.tax_fee,
        tft.market_fx_rate,
        tft.provider_tax_fee,
        tft.counter_party_amount,
        tft.provider_official_fx_rate,
        tft.provider_fx_rate,
        tft.provider_rate,
        iff(row_number() over (partition by tft.financial_account_id order by tft.created_at desc) = 1, true, false)
            as is_last_transaction_per_financial_account,
        count(iff(tft.reconciliation_id is not null, 1, null)) over (partition by tft.reconciliation_id) > 1 as is_grouped_reconciliation,
        tft.created_at,
        tft.deleted_at,
        tft._fivetran_synced as uploaded_at

    from {{ ref('stg_deel_treasury__financial_transactions') }} as tft
        left join {{ ref('stg_deel_treasury__users') }} as tu
            on tft.creator_id = tu.user_id
),

reconciled as (
    select
        reconciliation_id,
        is_reconciled as is_reconciled_within_window,
        created_at as reconciliation_created_at,
        dbt_valid_from,
        dbt_valid_to,
        date_trunc('day', dateadd(day, 7, created_at)) as created_at_plus_seven
    from {{ ref('treasury_reconciliation_snapshot') }}
    where created_at_plus_seven between dbt_valid_from and coalesce(dbt_valid_to, current_date())
)

select
    t.financial_transaction_id,
    t.financial_account_id,
    t.reconciliation_id,
    t.provider_ref,
    t.account_no,
    -- Strings
    t.currency,
    t.creator_type,
    t.creator_email,
    t.description,
    t.provider,
    t.connectivity_type,
    t.direction,
    t.counter_party_currency,
    t.provider_tax_fee_currency,
    -- Numerics
    t.amount,
    t.usd_amount,
    t.fee,
    t.tax_fee,
    t.market_fx_rate,
    t.provider_tax_fee,
    t.counter_party_amount,
    t.provider_official_fx_rate,
    t.provider_fx_rate,
    t.provider_rate,
    -- Booleans
    t.is_last_transaction_per_financial_account,
    r.is_reconciled_within_window,
    t.is_grouped_reconciliation,
    -- Dates

    -- Timestamps
    r.reconciliation_created_at,
    t.created_at,
    t.deleted_at,
    t.uploaded_at

from transactions as t
    left join reconciled as r
        on t.reconciliation_id = r.reconciliation_id

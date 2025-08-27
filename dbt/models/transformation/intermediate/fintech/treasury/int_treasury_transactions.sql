-- int_treasury_transactions

{{ config(
    materialized = 'incremental',
    unique_key = 'financial_transaction_id',
    schema = 'fintech',
    transient = false,
    incremental_strategy='delete+insert',
    on_schema_change = 'sync_all_columns',
    tags = ['quicksync', 'daily_full_refresh']
) }}

with financial_transactions as (
    select t.*
    from {{ ref('stg_deel_treasury__financial_transactions') }} as t
    {% if is_incremental() %} --noqa
        where t._fivetran_synced >= (select dateadd(day, -1, max(uploaded_at)) from {{ this }}) --noqa
    {% endif %} --noqa
),

payments_transactions as (
    select *
    from {{ ref('stg_deel_payments__transaction') }}
),

/*
    the following payment_transactions ctes are used to extract the payment_transaction_id for different providers
    each provider has a different join criteria
*/
payment_transactions_swift_matches as (
    select
        ft.financial_transaction_id,
        ft.reconciliation_id,
        pt.payment_transaction_id
    from financial_transactions as ft
        inner join payments_transactions as pt
            on
                ft.provider = pt.provider
                and ft.standard_value_id = pt.provider_ref
                and ft.bank_reference_id is not null
                and ft.bank_reference_id != 'nonref'
    where
        ft.provider = 'swift'
),

payment_transactions_wise_matches as (
    select
        ft.financial_transaction_id,
        ft.reconciliation_id,
        pt.payment_transaction_id
    from financial_transactions as ft
        inner join payments_transactions as pt
            on
                ft.provider = pt.provider
                and substr(ft.provider_ref, 10) = pt.provider_ref
    where
        ft.provider = 'wise'
        and (lower(ft.provider_ref) like 'outgoing-%' or lower(ft.provider_ref) like 'incoming-%')
),

payment_transactions_jpmorgan_matches_1 as (
    select
        ft.financial_transaction_id,
        ft.reconciliation_id,
        pt.payment_transaction_id
    from financial_transactions as ft
        inner join payments_transactions as pt
            on
                ft.provider = pt.provider
                and ft.provider_ref = pt.provider_ref
    where
        ft.provider = 'jpmorgan'
),

payment_transactions_jpmorgan_matches_2 as (
    select
        ft.financial_transaction_id,
        ft.reconciliation_id,
        pt.payment_transaction_id
    from financial_transactions as ft
        inner join payments_transactions as pt
            on
                ft.provider = pt.provider
                and ft.provider_ref_transaction_id = pt.provider_ref
    where
        ft.provider = 'jpmorgan'
),

payment_transactions_other_matches as (
    select
        ft.financial_transaction_id,
        ft.reconciliation_id,
        pt.payment_transaction_id
    from financial_transactions as ft
        inner join payments_transactions as pt
            on
                ft.provider = pt.provider
                and ft.provider_ref = pt.provider_ref
    where
        ft.provider in ('alviere', 'mercury', 'coinbase', 'citi')
),

payment_transactions_union as ( /* join all payment transaction providers ctes */
    select *
    from payment_transactions_swift_matches
    union all
    select *
    from payment_transactions_wise_matches
    union all
    select *
    from payment_transactions_jpmorgan_matches_1
    union all
    select *
    from payment_transactions_jpmorgan_matches_2
    union all
    select *
    from payment_transactions_other_matches
),

payment_transactions_union_rn as ( /* add flag if financial transaction has any duplicate payment transaction */
    select
        financial_transaction_id,
        reconciliation_id,
        payment_transaction_id,
        count(*) over (partition by financial_transaction_id) as count_financial_transaction,
        row_number() over (partition by financial_transaction_id order by payment_transaction_id desc) as rn_financial_transaction,
        count_financial_transaction > 1 as has_duplicate_payment_transaction_id
    from payment_transactions_union
    qualify
        rn_financial_transaction = 1 /* exclude duplicate cases, but flagging if the financial_transaction_id has a duplicate payment_transaction_id */
),

financial_transactions_joined as (
    select
        tft.financial_transaction_id,
        tft.financial_account_id,
        tft.reconciliation_id,
        tft.provider_ref,
        tft.account_no,
        pt.payment_transaction_id,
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
        pt.has_duplicate_payment_transaction_id,
        tft.created_at,
        tft.deleted_at,
        tft.transaction_value_date,
        tft.transaction_as_of_date,
        tft.transaction_as_of_date_time,
        tft._fivetran_synced as uploaded_at

    from financial_transactions as tft
        left join {{ ref('stg_deel_treasury__users') }} as tu
            on tft.creator_id = tu.user_id
        left join payment_transactions_union_rn as pt
            on tft.financial_transaction_id = pt.financial_transaction_id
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
),

final as (
    select
        -- IDS
        t.financial_transaction_id,
        t.financial_account_id,
        t.reconciliation_id,
        t.provider_ref,
        t.account_no,
        t.payment_transaction_id,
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
        t.has_duplicate_payment_transaction_id,
        -- Dates

        -- Timestamps
        r.reconciliation_created_at,
        t.created_at,
        t.deleted_at,
        t.transaction_value_date,
        t.transaction_as_of_date,
        t.transaction_as_of_date_time,
        t.uploaded_at

    from financial_transactions_joined as t
        left join reconciled as r
            on t.reconciliation_id = r.reconciliation_id
)

select *
from final

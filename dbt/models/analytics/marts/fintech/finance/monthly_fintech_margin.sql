-- monthly_fintech_margin

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with base_invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_credit_notes'),
        ref('int_payment_statements'),
        ref('int_refund_statements')
    ]) }}
),

int_contractor_withdrawals_fintech_margin as (
    select *
    from {{ ref('int_contractor_withdrawals_fintech_margin') }}
),

int_client_withdrawals_refund as (
    select *
    from {{ ref('int_client_withdrawals_refund') }}
),

int_fintech_parent_invoices as (
    select *
    from {{ ref('int_fintech_parent_invoices') }}
),

int_fintech_parent_invoices_attributes as (
    select *
    from {{ ref('int_fintech_parent_invoices_attributes') }}
),

int_treasury_transactions as (
    select *
    from {{ ref('int_treasury_transactions') }}
),

fintech_intercompany_transactions as (
    select *
    from {{ ref('fintech_intercompany_transactions') }} --to be referenced to transformation
),

int_fintech_refund_payin as (
    select *
    from {{ ref('int_fintech_refund_payin') }}
),

int_child_invoices as (
    select *
    from {{ ref('int_child_invoices') }}
),

fact_revenues_base as (
    select
        fr.*,
        coalesce(ci.parent_invoice_id, fr.invoice_id) as parent_invoice_id,
        rs.revenue_stream

    from {{ ref('fact_revenues_base') }} as fr
        left join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on fr.revenue_stream_id = rs.revenue_stream_id
        left join int_child_invoices as ci
            on fr.invoice_id = ci.invoice_id
),

external_manual_margins as (
    select
        transaction_type as type,
        sub_type,
        month,
        provider,
        0 as total_volumes_usd,
        case when type = 'revenue' then amount_usd else 0 end as revenue_usd,
        case when type = 'cost' then amount_usd else 0 end as cost_usd,
        revenue_usd - cost_usd as margin_usd,
        0 as payment_exchange_fixed_revenue_usd,
        0 as fx_final_usd_amount,
        0 as count_transactions,
        iff(transaction_id is null, true, false) as is_not_paid_revenue
    from {{ ref('stg_google_sheets_deel__manual_margins_fintech_monthly') }}
),

payout as (
    select
        date_trunc('month', withdrawal_paid_at) as month,
        tms_provider_name as provider,
        round(sum(final_withdrawal_amount_usd), 2) as total_volumes_usd,
        round(sum(fintech_revenue_usd), 2) as revenue_usd,
        round(sum(fintech_cost_usd), 2) as cost_usd,
        round(sum(fintech_margin_usd), 2) as margin_usd,
        round(sum(payout_exchange_fixed_revenue_usd), 2) as payment_exchange_fixed_revenue_usd,
        round(sum(iff(initial_withdrawal_currency = final_withdrawal_currency, 0, final_withdrawal_amount_usd)), 2) as fx_final_usd_amount,
        count(distinct transaction_id) as count_transactions,
        false as is_not_paid_revenue

    from int_contractor_withdrawals_fintech_margin
    where
        not is_deel_card
        and tms_provider_name not in ('coinbase', 'paysend')
    group by 1, 2
),

payout_null_provider as (
    -- This CTE is to differentiate contractor withdrawals that have tms_provider_name null ie that are not reconciled
    -- It is relevant when computing a revenue metric to achieve revenue parity with revenue models, but not for costs and margins
    select
        date_trunc('month', withdrawal_paid_at) as month,
        tms_provider_name as provider,
        round(sum(final_withdrawal_amount_usd), 2) as total_volumes_usd,
        round(sum(fintech_revenue_usd), 2) as revenue_usd,
        round(sum(fintech_cost_usd), 2) as cost_usd,
        round(sum(fintech_margin_usd), 2) as margin_usd,
        round(sum(payout_exchange_fixed_revenue_usd), 2) as payment_exchange_fixed_revenue_usd,
        round(sum(iff(initial_withdrawal_currency = final_withdrawal_currency, 0, final_withdrawal_amount_usd)), 2) as fx_final_usd_amount,
        count(distinct transaction_id) as count_transactions,
        false as is_not_paid_revenue
    from int_contractor_withdrawals_fintech_margin
    where
        not is_deel_card
        and tms_provider_name is null
    group by 1, 2
),

client_balance_withdrawal as (
    select
        date_trunc('month', withdrawal_paid_at) as month,
        provider,
        round(sum(final_withdrawal_amount_usd), 2) as total_volumes_usd,
        round(sum(revenue_usd), 2) as revenue_usd,
        round(sum(tms_fee_usd + extra_cost_usd), 2) as cost_usd,
        round(sum(revenue_usd - (tms_fee_usd + extra_cost_usd)), 2) as margin_usd,
        round(sum(payout_exchange_fixed_revenue_usd), 2) as payment_exchange_fixed_revenue_usd,
        round(sum(iff(initial_withdrawal_currency = final_withdrawal_currency, 0, final_withdrawal_amount_usd)), 2) as fx_final_usd_amount,
        count(distinct transaction_id) as count_transactions,
        false as is_not_paid_revenue

    from int_client_withdrawals_refund
    where
        is_client_balance_paired = true
        and unique_withdrawal_filter = true
    group by all
),

paysend_contractor_withdrawal as (
    select
        c.withdrawal_paid_at,
        c.tms_provider_name,
        c.fintech_revenue_usd,
        c.fintech_margin_usd,
        c.payout_exchange_fixed_revenue_usd,
        c.initial_withdrawal_currency,
        c.final_withdrawal_currency,
        c.final_withdrawal_amount_usd,
        c.transaction_id,
        case
            when
                c.tms_provider_name = 'paysend' and c.cashout_currency = 'USD' and c.tms_transaction_date < '2023-05-01'
                then 0.01 * c.total_cashout_usd
            when
                c.tms_provider_name = 'paysend' and c.cashout_currency = 'USD' and c.tms_transaction_date >= '2023-05-01'
                then least(0.01 * c.total_cashout_usd, 6)
        end as paysend_tms_provider_fixed_fee_usd,
        c.fintech_cost_usd

    from int_contractor_withdrawals_fintech_margin as c
    where
        not c.is_deel_card
        and c.tms_provider_name = 'paysend'
),

payout_paysend as (
    select
        date_trunc('month', withdrawal_paid_at) as month,
        tms_provider_name as provider,
        round(sum(final_withdrawal_amount_usd), 2) as total_volumes_usd,
        round(sum(fintech_revenue_usd), 2) as revenue_usd,
        round(sum(fintech_cost_usd + paysend_tms_provider_fixed_fee_usd), 2) as cost_usd,
        round(sum(fintech_margin_usd - paysend_tms_provider_fixed_fee_usd), 2) as margin_usd,
        round(sum(payout_exchange_fixed_revenue_usd), 2) as payment_exchange_fixed_revenue_usd,
        round(sum(iff(initial_withdrawal_currency = final_withdrawal_currency, 0, final_withdrawal_amount_usd)), 2) as fx_final_usd_amount,
        count(distinct transaction_id) as count_transactions,
        false as is_not_paid_revenue
    from paysend_contractor_withdrawal
    group by 1, 2
),

coinbase_withdrawal_amounts as (
    select
        date_trunc('month', withdrawal_paid_at) as month,
        tms_provider_name as provider,
        round(sum(final_withdrawal_amount_usd), 2) as total_volumes_usd,
        round(sum(fintech_revenue_usd), 2) as revenue_usd,
        round(sum(payout_exchange_fixed_revenue_usd), 2) as payment_exchange_fixed_revenue_usd,
        round(sum(iff(initial_withdrawal_currency = final_withdrawal_currency, 0, final_withdrawal_amount_usd)), 2) as fx_final_usd_amount,
        count(distinct transaction_id) as count_transactions,
        sum(iff(cashout_currency != 'USDC', initial_withdrawal_amount_usd, 0)) as sum_final_withdrawal_amount_usd
    from int_contractor_withdrawals_fintech_margin
    where
        not is_deel_card
        and tms_provider_name = 'coinbase'
    group by 1, 2
),

coinbase_costs as (
    select
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        10000 * 0.006 as fee_10000,
        fee_10000 + (50000 - 10000) * 0.004 as fee_50000,
        fee_50000 + (100000 - 50000) * 0.0025 as fee_100000,
        fee_100000 + (1000000 - 100000) * 0.0020 as fee_1000000,
        fee_1000000 + (15000000 - 1000000) * 0.0018 as fee_15000000,
        fee_15000000 + (75000000 - 15000000) * 0.0016 as fee_75000000,
        fee_75000000 + (250000000 - 75000000) * 0.0012 as fee_250000000,
        fee_250000000 + (4000000000 - 250000000) * 0.0008 as fee_400000000,
        case
            when sum_final_withdrawal_amount_usd <= 10000 then sum_final_withdrawal_amount_usd * 0.006
            when sum_final_withdrawal_amount_usd <= 50000 then fee_10000 + (sum_final_withdrawal_amount_usd - 10000) * 0.004
            when sum_final_withdrawal_amount_usd <= 100000 then fee_50000 + (sum_final_withdrawal_amount_usd - 50000) * 0.0025
            when sum_final_withdrawal_amount_usd <= 1000000 then fee_100000 + (sum_final_withdrawal_amount_usd - 100000) * 0.0020
            when sum_final_withdrawal_amount_usd <= 15000000 then fee_1000000 + (sum_final_withdrawal_amount_usd - 1000000) * 0.0018
            when sum_final_withdrawal_amount_usd <= 75000000 then fee_15000000 + (sum_final_withdrawal_amount_usd - 15000000) * 0.0016
            when sum_final_withdrawal_amount_usd <= 250000000 then fee_75000000 + (sum_final_withdrawal_amount_usd - 75000000) * 0.0012
            when sum_final_withdrawal_amount_usd <= 400000000 then fee_250000000 + (sum_final_withdrawal_amount_usd - 250000000) * 0.0008
            else fee_400000000 + (sum_final_withdrawal_amount_usd - 400000000) * 0.0005
        end as fee
    from coinbase_withdrawal_amounts
),

payout_coinbase as (
    select
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        round(fee, 2) as cost_usd,
        round(coalesce(revenue_usd, 0) - coalesce(fee, 0), 2) as margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        false as is_not_paid_revenue

    from coinbase_costs
),

payout_cards as (
    select
        date_trunc('month', cards_transaction_created_at) as month,
        tms_provider_name as provider,
        round(sum(final_withdrawal_amount_usd), 2) as total_volumes_usd,
        round(sum(fintech_revenue_usd), 2) as revenue_usd,
        round(sum(fintech_cost_usd), 2) as cost_usd,
        round(sum(fintech_margin_usd), 2) as margin_usd,
        round(sum(payout_exchange_fixed_revenue_usd), 2) as payment_exchange_fixed_revenue_usd,
        round(sum(iff(initial_withdrawal_currency = final_withdrawal_currency, 0, final_withdrawal_amount_usd)), 2) as fx_final_usd_amount,
        count(distinct transaction_id) as count_transactions,
        false as is_not_paid_revenue

    from int_contractor_withdrawals_fintech_margin
    where
        is_deel_card
        and tms_is_reconciled = true
    group by 1, 2
),

payout_cards_unreconciled as (
    select
        date_trunc('month', cards_transaction_created_at) as month,
        tms_provider_name as provider,
        round(sum(final_withdrawal_amount_usd), 2) as total_volumes_usd,
        round(sum(fintech_revenue_usd), 2) as revenue_usd,
        round(sum(fintech_cost_usd), 2) as cost_usd,
        round(sum(fintech_margin_usd), 2) as margin_usd,
        round(sum(payout_exchange_fixed_revenue_usd), 2) as payment_exchange_fixed_revenue_usd,
        round(sum(iff(initial_withdrawal_currency = final_withdrawal_currency, 0, final_withdrawal_amount_usd)), 2) as fx_final_usd_amount,
        count(distinct transaction_id) as count_transactions,
        false as is_not_paid_revenue

    from int_contractor_withdrawals_fintech_margin
    where
        is_deel_card
        and tms_is_reconciled = false
    group by 1, 2
),

base_payin as (
    -- This CTE removes duplicate invoices that cause duplication in fintech_revenue_usd
    -- This duplication usually stems from issues with reconciliation
    select
        pi.invoice_id,
        pi.paid_at,
        pi.provider,
        pi.fintech_revenue_usd,
        pi.fintech_fx_shield_revenue_usd,
        ai.late_payment_fee_revenue_usd,
        pi.tms_fees_usd,
        pi.fintech_margin_usd,
        pi.payin_provider_fixed_revenue_usd,
        pi.currency,
        pi.payment_currency,
        pi.payment_amount_usd,
        pi.shield_invoice_paid_at
    from int_fintech_parent_invoices as pi
        left join int_fintech_parent_invoices_attributes as ai
            on pi.invoice_id = ai.invoice_id
    where
        pi.status in ('paid', 'processing')
        and pi.unique_invoice_filter = true
),

payin as (
    select
        date_trunc('month', paid_at) as month,
        provider as provider,
        round(sum(payment_amount_usd), 2) as total_volumes_usd,
        round(sum(fintech_revenue_usd), 2) as revenue_usd,
        round(sum(tms_fees_usd), 2) as cost_usd,
        round(sum(fintech_margin_usd), 2) as margin_usd,
        round(sum(payin_provider_fixed_revenue_usd), 2) as payment_exchange_fixed_revenue_usd,
        round(sum(iff(currency = payment_currency, 0, payment_amount_usd)), 2) as fx_final_usd_amount,
        count(distinct invoice_id) as count_transactions,
        false as is_not_paid_revenue

    from base_payin
    group by 1, 2
),

child_invoices_gmv as (
    select
        date_trunc(month, bi.paid_at) as month,
        p.provider,
        sum(bi.amount_usd) as total_volumes_usd,
        0 as revenue_usd,
        0 as cost_usd,
        0 as margin_usd,
        0 as payment_exchange_fixed_revenue_usd,
        0 as fx_final_usd_amount,
        0 as count_transactions,
        true as is_not_paid_revenue
    from base_invoices as bi
        left join base_payin as p
            on bi.parent_invoice_id = p.invoice_id
    where
        bi.contract_id not in (-223, -200)
        and bi.is_parent_invoice = false
        and bi.status in ('paid', 'processing')
        and bi.type not in ('CREDIT_NOTE', 'REFUND_STATEMENT')
    group by all
),

payin_margin_ajusted_child_gmv as (
    -- in the company, the GMV reported is from child invoices using the revenue dashboard definition (https://deel.cloud.looker.com/dashboards/5)
    -- this CTE will adjust the parent pay-in GMV to match with the company's GMV
    select
        ci.month,
        ci.provider,
        ci.total_volumes_usd - p.total_volumes_usd as total_volumes_usd,
        0 as revenue_usd,
        0 as cost_usd,
        0 as margin_usd,
        0 as payment_exchange_fixed_revenue_usd,
        0 as fx_final_usd_amount,
        0 as count_transactions,
        true as is_not_paid_revenue
    from child_invoices_gmv as ci
        left join payin as p
            on
                ci.month = p.month
                and coalesce(ci.provider, '') = coalesce(p.provider, '') --join null providers
),

payin_shield as (
    select
        date_trunc('month', shield_invoice_paid_at) as month,
        provider as provider,
        round(sum(0), 2) as total_volumes_usd,
        round(sum(coalesce(fintech_fx_shield_revenue_usd, 0)), 2) as revenue_usd,
        0 as cost_usd,
        round(sum(coalesce(fintech_fx_shield_revenue_usd, 0)), 2) as margin_usd,
        0 as payment_exchange_fixed_revenue_usd,
        0 as fx_final_usd_amount,
        0 as count_transactions,
        false as is_not_paid_revenue

    from base_payin
    group by 1, 2
),

tms_stripe_costs as (
    /*
    stripe pay-in stripe costs come in a bulk sum +-2 days after the transaction, they are just costs transactions and are not reconciled
    the only way to flag these transactions is using the financial transaction description
    the date used is the date inside the financial transaction description
     */
    select
        provider,
        cast(regexp_substr(description, '\\d{4}-\\d{2}-\\d{2}') as date) as card_payment_date, --YYYY-MM-DD format. if it has a YYYY-MM-DD - YYYY-MM-DD string, it will
        trim(regexp_substr(description, '^[^(]+')) as first_part,
        ltrim(trim(regexp_substr(description, '\\):\\s*(.*)$'), ')'), ': ') as last_part,
        date_trunc(month, card_payment_date) as card_payment_month,
        iff(direction = 'INCOMING', usd_amount * -1, usd_amount) as usd_amount
    from int_treasury_transactions
    where
        provider = 'stripe'
        and (
            description like 'Card payments%'
            or description like 'Authorization Optimization%'
            or description like 'Network Tokens%'
            or description like 'Card Account Updater (CAU)%'
        )
),

stripe_costs as (-- only as costs, the financial transaction volume and revenue is already counted in the payin cte
    select
        card_payment_month as month,
        provider,
        0 as total_volumes_usd,
        0 as revenue_usd,
        sum(usd_amount) as cost_usd,
        0 as margin_usd,
        0 as payment_exchange_fixed_revenue_usd,
        0 as fx_final_usd_amount,
        0 as count_transactions,
        false as is_not_paid_revenue
    from tms_stripe_costs
    group by all
),

intercompany as (
    select
        date_trunc('month', receiver_created_at) as month,
        receiver_provider as provider,
        round(sum(buyer_amount_usd), 2) as total_volumes_usd,
        0 as revenue_usd,
        round(sum(total_costs_usd), 2) as cost_usd,
        -round(sum(total_costs_usd), 2) as margin_usd,
        0 as payment_exchange_fixed_revenue_usd,
        round(sum(iff(bool_is_currency_buyer_receiver_the_same = 1, 0, receiver_amount_usd)), 2) as fx_final_usd_amount,
        count(distinct intercompany_transaction_id) as count_transactions,
        false as is_not_paid_revenue

    from fintech_intercompany_transactions
    where is_wise = 'Yes'
    group by 1, 2
),

not_paid_invoices as (
    select
        date_trunc(month, tr.revenue_date) as month,
        null as provider,
        round(sum(fi.amount_usd), 2) as total_volumes_usd,
        round(sum(tr.revenue_in_usd), 2) as revenue_usd,
        null as cost_usd,
        round(sum(tr.revenue_in_usd), 2) as margin_usd,
        null as payment_exchange_fixed_revenue_usd,
        null as fx_final_usd_amount,
        count(distinct fi.invoice_id) as count_transactions,
        false as is_not_paid_revenue

    from base_invoices as fi
        inner join fact_revenues_base as tr
            on
                fi.invoice_id = tr.parent_invoice_id
                and tr.revenue_category = 'Fintech invoice'
                and tr.revenue_stream != 'late_payment_fee'
    where
        fi.status not in ('paid', 'processing')
        and fi.is_parent_invoice = true
    group by all
),

payin_late_payment_fee as (
    /*
    The invoice total_volume, payment_exchange_fixed_revenue, fx_final_usd_amount and count_transactions are already in the payin cte
    if we add these fields here again, we'll be double counting it.
     */
    select
        date_trunc('month', tr.revenue_date) as month,
        fm.provider as provider,
        0 as total_volumes_usd,
        round(sum(coalesce(tr.revenue_in_usd, 0)), 2) as revenue_usd,
        0 as cost_usd,
        round(sum(coalesce(tr.revenue_in_usd, 0)), 2) as margin_usd,
        0 as payment_exchange_fixed_revenue_usd,
        0 as fx_final_usd_amount,
        0 as count_transactions,
        false as is_not_paid_revenue

    from base_invoices as fi
        inner join fact_revenues_base as tr
            on
                fi.invoice_id = tr.invoice_id
                and tr.revenue_stream = 'late_payment_fee'
        left join int_fintech_parent_invoices as fm
            on
                fi.parent_invoice_id = fm.invoice_id
                and fi.status = 'paid'
    group by all
),

refund as (
    select
        date_trunc('month', paid_at) as month,
        provider as provider,
        round(sum(payment_amount_usd), 2) as total_volumes_usd,
        round(sum(fintech_revenue_usd - coalesce(fee_usd, 0)), 2) as revenue_usd,
        round(sum(total_fees_usd), 2) as cost_usd,
        round(sum(fintech_margin_usd), 2) as margin_usd,
        0 as payment_exchange_fixed_revenue_usd,
        round(sum(iff(currency = payment_currency, 0, payment_amount_usd)), 2) as fx_final_usd_amount,
        count(distinct invoice_id) as count_transactions,
        true as is_not_paid_revenue

    from int_fintech_refund_payin
    group by all
),

unioned as (
    select
        'payout_margin' as type,
        'contractor_withdrawals_margin' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        is_not_paid_revenue

    from payout
    where month is not null

    union all

    select
        'payout_margin' as type,
        'contractor_withdrawals_margin_unreconciled' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        is_not_paid_revenue

    from payout_null_provider
    where month is not null

    union all

    select
        'payout_margin' as type,
        'contractor_withdrawals_margin' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        is_not_paid_revenue

    from payout_paysend
    where month is not null

    union all

    select
        'payout_margin' as type,
        'contractor_withdrawals_margin' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        is_not_paid_revenue

    from payout_coinbase
    where month is not null

    union all

    select
        'payout_margin' as type,
        'cards_margin' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        is_not_paid_revenue

    from payout_cards
    where month is not null

    union all

    select
        'payout_margin' as type,
        'cards_margin_unreconciled' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        is_not_paid_revenue

    from payout_cards_unreconciled
    where month is not null

    union all

    select
        'payout_margin' as type,
        'wise_interco_margin' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        is_not_paid_revenue

    from intercompany
    where month is not null

    union all

    select
        'payout_margin' as type,
        'client_balance_withdrawals' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        is_not_paid_revenue

    from client_balance_withdrawal
    where month is not null

    union all

    select
        'payin_margin' as type,
        'payin_margin' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        is_not_paid_revenue

    from payin
    where month is not null

    union all

    select
        'payin_margin' as type,
        'payin_margin' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        is_not_paid_revenue

    from stripe_costs
    where month is not null

    union all

    select
        'payin_margin' as type,
        'payin_margin_adjusted_child_invoice_gmv' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        is_not_paid_revenue

    from payin_margin_ajusted_child_gmv
    where month is not null

    union all

    select
        'payin_margin' as type,
        'shield' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        is_not_paid_revenue

    from payin_shield
    where month is not null

    union all

    select
        'payin_margin' as type,
        'refund' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        is_not_paid_revenue

    from refund
    where month is not null

    union all

    select
        'payin_margin' as type,
        'not_paid_invoices' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        is_not_paid_revenue

    from not_paid_invoices
    where month is not null

    union all

    select
        'payin_margin' as type,
        'late_payment_fee' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        is_not_paid_revenue

    from payin_late_payment_fee
    where month is not null

    union all

    select
        type,
        sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        is_not_paid_revenue

    from external_manual_margins
    where month is not null
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['type', 'sub_type', 'month', 'provider','revenue_usd','cost_usd']) }}
            as monthly_fintech_margin_id,
        -- Strings
        sub_type,
        type,
        provider,
        -- Numerics
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        fx_final_usd_amount,
        count_transactions,
        -- Booleans
        is_not_paid_revenue,

        -- Dates
        month
    -- Timestamps

    -- Semi-structured data
    from unioned
)

select *
from final
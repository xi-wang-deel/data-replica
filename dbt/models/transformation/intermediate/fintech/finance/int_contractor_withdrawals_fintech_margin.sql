-- int_contractor_withdrawals_fintech_margin.sql

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with fact_withdrawals as (
    select *
    from {{ ref('fact_withdrawals') }}
),

int_payments_payment as (
    select *
    from {{ ref('int_payments_payment') }}
    where
        is_treasury_transfer_payment = false
        and is_payment_request_part_payment = false
),

int_contracts as (
    select *
    from {{ ref('int_contracts') }}
),

fact_revenues_base as (
    select *
    from {{ ref('fact_revenues_base') }}
),

int_transactions as (
    select *
    from {{ ref('int_transactions') }}
),

int_deel_card_transactions as (
    select *
    from {{ ref('int_deel_card_transactions') }}
),

fact_payments as (
    select *
    from {{ ref('int_payments') }}
),

int_contractor_balances_cumulative as (
    select *
    from {{ ref('int_contractor_balances_cumulative') }}
    where transaction_type = 'pay_out'
),

tms_base as ( --base CTE with all TMS data
    select
        *,
        provider = 'dlocal' as is_provider_dlocal,
        row_number() over (partition by reconciliation_id order by abs(counter_party_amount) desc) as rn_reconciliation_counter_party_amount
    from {{ ref('int_reconciliation_withdrawals') }}
    where
        direction = 'OUTGOING'
        and is_processed = true
),

base_withdrawals as (
    select
        w.withdrawal_id,
        w.transaction_id,
        w.withdrawer_profile_id,
        w.payment_method,
        w.payment_method = 'deel_card' as is_deel_card,
        w.type,
        w.country,
        w.conversion_rate,
        w.transaction_currency,
        w.settlement_currency,
        w.settlement_amount,
        w.custom_payment_method as withdrawal_custom_payment_method,
        w.transaction_currency as initial_withdrawal_currency,
        w.transaction_amount as withdrawal_amount,
        w.withdrawal_amount_usd as withdrawal_amount_usd,
        w.created_at,
        w.paid_at,
        w._fivetran_synced,

        tr.currency_fx_rate as transaction_currency_fx_rate,
        round(iff(is_deel_card, coalesce(tr.deel_card_tx_id, p.provider_ref), null), 0)::string as card_transaction_id,
        iff(is_deel_card, tr.transaction_country, w.country) as withdrawal_country
    from fact_withdrawals as w
        left join int_payments_payment as p
            on w.transaction_id = p.transaction_id
        left join int_transactions as tr
            on w.transaction_id = tr.transaction_id
    where
        w.status = 'paid'
        and w.purpose in ('contractor_payment', 'nium_account_closure')
        and w.withdrawal_id not in (24503, 116, 136, 2212, 6996, 6078, 6995) -- issue from 2019 & 2020. 7 withdrawal with $0 amounts. Not possible to withdraw 0 dollars
),

base_new_cards_ids as (
    /*
    This is a custom logic to capture the new card fee and card delivery fee to the withdrawal.
    These fees are in the withdrawal amount, but the associated card_transaction is liked through the transaction_group_id
    */
    select
        f.fee_id as revenue_card_transaction_id,
        c.transaction_group_id as withdrawal_card_transaction_id,
        max(c.merchant_name = 'Deel Inc. - New Card Fee') as has_new_card_fee,
        max(c.merchant_name = 'Deel Inc. - Card Delivery Fee') as has_delivery_fee
    from {{ ref('int_deel_card_fees') }} as f
        left join {{ ref('int_deel_card_transactions') }} as c
            on
                f.card_id = c.card_id
                and f.description = c.merchant_name
    where
        withdrawal_card_transaction_id is not null
        and revenue_card_transaction_id is not null
    group by all
    having
        has_new_card_fee or has_delivery_fee
),

withdrawals_revenues as (
    select
        transaction_id,
        sum(iff(revenue_stream_id = 17, revenue_in_local_currency, 0)) as fx_payout_spread_revenue,
        sum(iff(revenue_stream_id = 17, revenue_in_usd, 0)) as fx_payout_spread_revenue_usd,
        sum(iff(revenue_stream_id = 23, revenue_in_local_currency, 0)) as payout_exchange_fixed_revenue,
        sum(iff(revenue_stream_id = 23, revenue_in_usd, 0)) as payout_exchange_fixed_revenue_usd,
        sum(iff(revenue_stream_id = 24, revenue_in_local_currency, 0)) as payout_exchange_variable_revenue,
        sum(iff(revenue_stream_id = 24, revenue_in_usd, 0)) as payout_exchange_variable_revenue_usd,
        sum(iff(revenue_stream_id = 25, revenue_in_local_currency, 0)) as provider_fixed_revenue,
        sum(iff(revenue_stream_id = 25, revenue_in_usd, 0)) as provider_fixed_revenue_usd,
        sum(iff(revenue_stream_id = 26, revenue_in_local_currency, 0)) as provider_variable_revenue,
        sum(iff(revenue_stream_id = 26, revenue_in_usd, 0)) as provider_variable_revenue_usd,
        sum(iff(revenue_stream_id = 30, revenue_in_local_currency, 0)) as transfer_wise_fee_revenue,
        sum(iff(revenue_stream_id = 30, revenue_in_usd, 0)) as transfer_wise_fee_revenue_usd,
        sum(iff(revenue_stream_id = 77, revenue_in_local_currency, 0)) as provider_cross_border_fee,
        sum(iff(revenue_stream_id = 77, revenue_in_usd, 0)) as provider_cross_border_fee_usd,
        sum(revenue_in_local_currency) as revenue_local_currency,
        sum(revenue_in_usd) as revenue_usd,
        div0(revenue_usd, revenue_local_currency) as fx_ratio
    from fact_revenues_base
    where
        revenue_category = 'Fintech withdrawal'
    group by all
),

cte_to_flag_deel_contractors as (
    select
        worker_profile_id as contractor_profile_id,
        boolor_agg(organization_id in (3536, 72564, 5650, 3940, 17757, 39203)) as is_internal_deel_contractor

    from int_contracts
    group by all
),

tms_base_reconciliation_sum as (-- Aggregate numeric fields per reconciliation_id. This is necessary for providers with many transactions per document
    select
        reconciliation_id,
        sum(amount) as amount,
        sum(usd_amount) as usd_amount,
        sum(fee) as fee,
        sum(counter_party_amount) as counter_party_amount,
        sum(provider_tax_fee) as provider_tax_fee

    from tms_base
    group by all
),

tms_base_table as (-- union reconciliations per different providers.
    select
        reconciliation_id,
        provider,
        is_provider_dlocal,
        financial_account_id,
        attachment_currency,
        attachment_amount,
        type,
        is_reconciled,
        attachment_counter_party_currency,
        attachment_counter_party_amount,
        reconciled_at,
        withdrawal_id,
        financial_transaction_id,
        created_at,
        provider_rate,
        provider_fx_rate,
        currency,
        provider_official_fx_rate,
        market_fx_rate,
        provider_tax_fee_currency,
        amount,
        usd_amount,
        fee,
        counter_party_amount,
        provider_tax_fee

    from tms_base
    where
        provider not in ('bvnk') or provider is null

    union all

    /*
    normal providers have a 1:1 relationship between withdrawal and financial transaction
    bvnk provides 2 transactions and one reconciliation: one for the cashout amount and one for fees.
    The bnvk fee transaction will have counter_party_amount = 0
    The aggregation will always prioritize the cashout fields, thus ordering by the counter_party_amount using rn_reconciliation_counter_party_amount
    */
    select
        b.reconciliation_id,
        b.provider,
        b.is_provider_dlocal,
        b.financial_account_id,
        b.attachment_currency,
        b.attachment_amount,
        b.type,
        b.is_reconciled,
        b.attachment_counter_party_currency,
        b.attachment_counter_party_amount,
        b.reconciled_at,
        b.withdrawal_id,
        b.financial_transaction_id,
        b.created_at,
        b.provider_rate,
        b.provider_fx_rate,
        b.currency,
        b.provider_official_fx_rate,
        b.market_fx_rate,
        b.provider_tax_fee_currency,
        r.amount,
        r.usd_amount,
        r.fee,
        r.counter_party_amount,
        r.provider_tax_fee

    from tms_base as b
        left join tms_base_reconciliation_sum as r
            on b.reconciliation_id = r.reconciliation_id
    where
        b.provider in ('bvnk')
        and b.rn_reconciliation_counter_party_amount = 1
    group by all
),

cards_revenues as ( -- deel cards revenue
    select
        case
            when r.revenue_stream_id in ('2', '4') then coalesce(b.withdrawal_card_transaction_id, r.card_transaction_id)
            else r.card_transaction_id
        end as card_transaction_id,
        sum(iff(r.revenue_stream_id in ('2'), r.revenue_in_usd, 0)) as deel_card_delivery_revenue_usd,
        sum(iff(r.revenue_stream_id in ('4'), r.revenue_in_usd, 0)) as deel_cards_new_revenue_usd,
        sum(iff(r.revenue_stream_id in ('13'), r.revenue_in_usd, 0)) as fx_deel_cards_revenue_usd,
        sum(r.revenue_in_usd) as revenue_in_usd
    from fact_revenues_base as r
        left join base_new_cards_ids as b
            on r.card_transaction_id = b.revenue_card_transaction_id
    where
        r.revenue_category = 'Fintech cards'
        and r.revenue_stream_id in (2, 4, 13)
    group by all
),

nium_airwallex_payment_provider as (
    select
        w.withdrawal_id,
        case
            when c.card_issuer_id = 1 then 'nium'
            when c.card_issuer_id = 2 then 'airwallex'
            else 'other_deel_card'
        end as payment_provider_name_deel_card

    from base_withdrawals as w
        left join int_transactions as t
            on w.transaction_id = t.transaction_id
        left join int_deel_card_transactions as c
            on t.deel_card_tx_id = c.card_transaction_id
    where c.card_issuer_id is not null
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['w.withdrawal_id', 't.financial_transaction_id', 'c.contractor_profile_id']) }} as unique_key,
        w.withdrawal_id,
        w.transaction_id,
        w.withdrawer_profile_id as contractor_profile_id,
        t.financial_transaction_id as tms_financial_transaction_id,
        t.reconciliation_id as tms_reconciliation_id,
        t.financial_account_id as tms_financial_account_id,
        p.payment_id as payment_id,
        w.card_transaction_id,

        -- Strings
        w.payment_method,
        iff(w.is_deel_card, cards.type, w.type) as type,
        w.withdrawal_custom_payment_method,
        w.withdrawal_country,
        iff(w.is_deel_card, cards.status, p.status) as status,
        t.provider as tms_provider_name,
        case
            when w.is_deel_card then coalesce(na.payment_provider_name_deel_card, t.provider)
            when p.provider is not null then p.provider
            when p.provider is null then t.provider
        end as payment_provider_name,
        coalesce(w.transaction_currency, w.settlement_currency) as initial_withdrawal_currency,
        t.type as tms_reconciliation_type,
        case
            when w.is_deel_card then t.currency
            when p.amount is not null then p.currency
            when p.amount is null then initial_withdrawal_currency
        end as final_withdrawal_currency,
        t.currency as cashout_currency,

        -- Numerics
        coalesce(w.withdrawal_amount, w.settlement_amount) as initial_withdrawal_amount,
        case
            when w.withdrawal_amount_usd is not null then w.withdrawal_amount_usd
            -- if initial withdrawal amount is null, use the settlement amount (2024-07: all null initial withdrawal amount null are settlement_currency = 'USD')
            when w.withdrawal_amount_usd is null and w.settlement_currency = 'USD' then w.settlement_amount
        end as db_initial_withdrawal_amount_usd,
        case
            -- Cases when the live rate of the initial withdrawal and final withdrawal are different.
            -- it happens for high amounts where there's a need for approval, and the approval takes more than 1 day
            when
                (
                    final_withdrawal_currency = 'USD'
                    and initial_withdrawal_currency != 'USD'
                    and (initial_withdrawal_amount * p.fx_rate_currency) is not null
                )
                then initial_withdrawal_amount * p.fx_rate_currency
            else db_initial_withdrawal_amount_usd
        end as initial_withdrawal_amount_usd, --- recalculate new USD withdrawal amount at the time of payment
        iff(w.is_deel_card, 0, r.fx_payout_spread_revenue) as fx_payout_spread_revenue,
        iff(w.is_deel_card, 0, r.fx_payout_spread_revenue_usd) as fx_payout_spread_revenue_usd,
        iff(w.is_deel_card, 0, r.payout_exchange_fixed_revenue) as payout_exchange_fixed_revenue,
        iff(w.is_deel_card, 0, r.payout_exchange_fixed_revenue_usd) as payout_exchange_fixed_revenue_usd,
        iff(w.is_deel_card, 0, r.payout_exchange_variable_revenue) as payout_exchange_variable_revenue,
        iff(w.is_deel_card, 0, r.payout_exchange_variable_revenue_usd) as payout_exchange_variable_revenue_usd,
        iff(w.is_deel_card, 0, r.provider_fixed_revenue) as provider_fixed_revenue,
        iff(w.is_deel_card, 0, r.provider_fixed_revenue_usd) as provider_fixed_revenue_usd,
        iff(w.is_deel_card, 0, r.provider_variable_revenue) as provider_variable_revenue,
        iff(w.is_deel_card, 0, r.provider_variable_revenue_usd) as provider_variable_revenue_usd,
        iff(w.is_deel_card, 0, r.transfer_wise_fee_revenue) as transfer_wise_fee_revenue,
        iff(w.is_deel_card, 0, r.transfer_wise_fee_revenue_usd) as transfer_wise_fee_revenue_usd,
        iff(w.is_deel_card, 0, r.provider_cross_border_fee) as provider_cross_border_revenue,
        iff(w.is_deel_card, 0, r.provider_cross_border_fee_usd) as provider_cross_border_revenue_usd,
        round(div0(payout_exchange_variable_revenue, initial_withdrawal_amount), 4) as calculated_exchanged_variable_pct,
        iff(w.is_deel_card, rcard.deel_cards_new_revenue_usd, 0) as deel_cards_new_revenue_usd,
        iff(w.is_deel_card, rcard.deel_card_delivery_revenue_usd, 0) as deel_card_delivery_revenue_usd,
        iff(w.is_deel_card, rcard.fx_deel_cards_revenue_usd, 0) as fx_deel_cards_revenue_usd,

        iff(
            w.is_deel_card,
            (initial_withdrawal_amount / t.amount),
            iff(w.transaction_currency = 'USD', p.fees_user_rate, p.fees_user_rate * nullif(w.conversion_rate, 0))
        ) as payment_platform_conversion_applied_rate,
        iff(
            w.is_deel_card,
            w.transaction_currency_fx_rate,
            iff(w.transaction_currency = 'USD', p.fx_rate_currency, p.fx_rate_currency * nullif(w.conversion_rate, 0))
        ) as payment_platform_conversion_live_rate,
        iff(
            w.is_deel_card,
            round(div0(rcard.fx_deel_cards_revenue_usd, initial_withdrawal_amount_usd), 4),
            round(div0(p.fees_fx_spread, initial_withdrawal_amount), 4)
        ) as calculated_deel_variable_fx_spread_pct,

        case
            when w.is_deel_card and t.amount is not null then t.amount
            -- if the tms amount is null, use the initial withdrawal amount
            when w.is_deel_card and t.amount is null then initial_withdrawal_amount
            when p.amount is not null then p.amount
            when p.amount is null then initial_withdrawal_amount
        end as final_withdrawal_amount,
        case
            when w.is_deel_card and t.usd_amount is not null then t.usd_amount
            -- if the tms amount is null, use the initial withdrawal amount
            when w.is_deel_card and t.usd_amount is null then initial_withdrawal_amount_usd
            when final_withdrawal_currency = 'USD' then final_withdrawal_amount
            when p.to_currency = 'USD' then p.to_currency_amount
            when p.amount is not null then p.amount / payment_platform_conversion_live_rate
            when p.amount is null then initial_withdrawal_amount_usd
        end as final_withdrawal_amount_usd,
        case
            when final_withdrawal_currency = t.currency then 1
            when t.is_provider_dlocal then t.provider_fx_rate
            when t.provider = 'paysend' then (final_withdrawal_amount / t.amount)
            when t.currency = 'USD' then (final_withdrawal_amount / (t.amount - t.fee))
            else t.provider_fx_rate
        end as provider_applied_rate,
        t.amount as total_cashout_lc,
        t.usd_amount as total_cashout_usd,
        case
            when p.currency != t.currency and t.market_fx_rate is not null and t.market_fx_rate != 1 then t.market_fx_rate
            when p.currency != t.currency then payment_platform_conversion_live_rate
            else 1
        end as tms_conversion_live_rate,
        case
            when t.provider in ('dlocal') and t.provider_official_fx_rate is not null then t.provider_official_fx_rate
            when t.provider in ('dlocal') then tms_conversion_live_rate
        end as provider_live_rate,
        case
            when tms_provider_name = 'paysend' then 0
            else t.fee
        end as tms_provider_fixed_fee,
        case
            when tms_provider_name = 'paysend' then 0
            else t.fee * (t.usd_amount / t.amount)
        end as tms_provider_fixed_fee_usd,
        coalesce(t.provider_tax_fee, 0) as tms_provider_tax_fee,
        iff(t.provider_tax_fee_currency = 'USD', tms_provider_tax_fee, tms_provider_tax_fee / nullif(tms_conversion_live_rate, 0))
            as tms_provider_tax_fee_usd,
        iff(final_withdrawal_currency = t.currency, false, true) as is_provider_running_fx_conversion,
        case
            when p.currency = t.currency then 0
            when t.is_provider_dlocal then final_withdrawal_amount * (1 / nullif(t.provider_fx_rate, 0) - 1 / nullif(provider_live_rate, 0))
            when
                t.provider in ('jpmorgan', 'paysend', 'payoneer', 'rapyd')
                then final_withdrawal_amount * (1 / nullif(provider_applied_rate, 0) - 1 / nullif(tms_conversion_live_rate, 0))
            else 0
        end as provider_fx_spread_fee,
        case
            when p.currency = t.currency then 0
            when
                t.is_provider_dlocal and t.provider_official_fx_rate is not null
                then round(1 - (nullif(t.provider_fx_rate, 0) / nullif(t.provider_official_fx_rate, 0)), 4)
            when t.is_provider_dlocal then round(1 - (nullif(t.provider_fx_rate, 0) / nullif(tms_conversion_live_rate, 0)), 4)
            else 0
        end as calculated_provider_variable_fx_spread_pct,
        case
            when p.currency = t.currency then 0
            when t.is_provider_dlocal then final_withdrawal_amount * (1 / nullif(provider_live_rate, 0) - 1 / nullif(tms_conversion_live_rate, 0))
            when
                t.provider in ('wise', 'revolut')
                then final_withdrawal_amount * (1 / nullif(provider_applied_rate, 0) - 1 / nullif(tms_conversion_live_rate, 0))
            else 0
        end as provider_fx_fee_diff_live_rate,
        case
            when final_withdrawal_currency = 'USD' then 0
            when
                is_provider_running_fx_conversion = true
                then final_withdrawal_amount * (1 / tms_conversion_live_rate - 1 / payment_platform_conversion_live_rate)
            when
                t.provider in ('wise', 'revolut')
                then final_withdrawal_amount * ((t.usd_amount / t.amount) - (1 / payment_platform_conversion_live_rate))
            else 0
        end as impact_diff_rate_platform_vs_tms,
        iff(
            w.is_deel_card,
            coalesce(rcard.revenue_in_usd, 0),
            iff(r.revenue_usd > 0, coalesce(r.revenue_usd, 0), 0)
        ) as fintech_revenue_usd,
        case
            when
                (
                    final_withdrawal_currency = 'USD'
                    and initial_withdrawal_currency != 'USD'
                    and (fintech_revenue_usd * (p.fx_rate_currency * w.conversion_rate - 1)) is not null
                )
                then fintech_revenue_usd * (p.fx_rate_currency * w.conversion_rate - 1)
            else 0
        end as impact_revaluation_fintech_revenue_usd, ---(how much more/less revenue using payment rate instead of withdrawal rate)
        (
            coalesce(tms_provider_fixed_fee_usd, 0)
            + coalesce(tms_provider_tax_fee_usd, 0)
            + coalesce(provider_fx_spread_fee, 0)
            + coalesce(provider_fx_fee_diff_live_rate, 0)
            + coalesce(impact_diff_rate_platform_vs_tms, 0)
        ) as fintech_cost_usd,
        (coalesce(fintech_revenue_usd, 0) - coalesce(fintech_cost_usd, 0)) as fintech_margin_usd,
        round(coalesce(db_initial_withdrawal_amount_usd, 0) - coalesce(final_withdrawal_amount_usd, 0) - coalesce(fintech_revenue_usd, 0), 2)
            as db_fintech_revenue_reconciliation_usd,
        round(
            (initial_withdrawal_amount_usd - coalesce(final_withdrawal_amount_usd, 0))
            - (fintech_revenue_usd + impact_revaluation_fintech_revenue_usd),
            2
        ) as fintech_revenue_reconciliation_usd,
        round(coalesce(total_cashout_usd, 0) - coalesce(final_withdrawal_amount_usd, 0) - coalesce(fintech_cost_usd, 0), 2)
            as fintech_cost_reconciliation_usd,
        round((fintech_revenue_reconciliation_usd + fintech_cost_reconciliation_usd), 2) as final_cash_gap_reconciliation_usd,
        -- Booleans
        coalesce(t.is_reconciled, false) as tms_is_reconciled,
        c.is_internal_deel_contractor,
        w.is_deel_card,
        count(*) over (partition by w.withdrawal_id) > 1 as is_duplicated_withdrawal,
        cbc.transaction_id is not null as is_paired_contractor_balance,
        coalesce(abs(case when cbc.transaction_id is not null then cbc.amount_local_currency + initial_withdrawal_amount end) < 1, false)
            as is_contractor_balance_amount_consistent,
        -- Dates

        -- Timestamps
        p.created_at as payment_created_at,
        w.created_at as withdrawal_created_at,
        w.paid_at as withdrawal_paid_at,
        cards.created_at as cards_transaction_created_at,
        t.created_at as tms_transaction_date,
        t.reconciled_at,
        w._fivetran_synced

        -- Semi-structured data
    from
        base_withdrawals as w
        left join tms_base_table as t
            on w.withdrawal_id = t.withdrawal_id
        left join fact_payments as p
            on w.transaction_id = p.transaction_id
        left join withdrawals_revenues as r
            on p.transaction_id = r.transaction_id
        left join cte_to_flag_deel_contractors as c
            on w.withdrawer_profile_id = c.contractor_profile_id
        left join int_contractor_balances_cumulative as cbc
            on w.transaction_id = cbc.transaction_id

        /*deel cards*/
        left join cards_revenues as rcard
            on w.card_transaction_id = rcard.card_transaction_id
        left join int_deel_card_transactions as cards
            on w.card_transaction_id = cards.card_transaction_id
        left join nium_airwallex_payment_provider as na
            on w.withdrawal_id = na.withdrawal_id
)

select *
from final

-- int_contractor_balances

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'transaction_id',
    tags = ['hourly']
  )
}}

with int_contractor_balances_cumulative as (
    select *
    from {{ ref('int_contractor_balances_cumulative') }}
),

int_transactions as (-- fact_transaction
    select
        transaction_id,
        profile_id,
        contract_id,
        iff(contract_id = -218, try_cast(item_id as int), invoice_id) as invoice_id, /* for this contract, the invoice_id is null in int_transactions */
        advance_id,
        item_id,
        repayment_id,
        deel_card_tx_id as card_transaction_id,
        transaction_type,
        currency,
        amount,
        amount_usd,
        created_at,
        _fivetran_synced

    from {{ ref('int_transactions') }}
),

fact_withdrawals as (
    select *
    from {{ ref('fact_withdrawals') }}
),

int_fintech_child_invoices as (
    select *
    from {{ ref('int_fintech_child_invoices') }}
    where
        invoice_id not in (835592) -- 2021 invoice; two invoices with the same contractor_tx_id causing duplication in the model, only one case now might need a qualify in the future
),

int_deel_advances as (
    select *
    from {{ ref('int_deel_advances') }}
),

contractor_withdrawals_fintech_margin as ( -- fintech withdrawal data.
    select
        transaction_id,
        withdrawal_id,
        initial_withdrawal_amount,
        initial_withdrawal_amount_usd,
        provider_cross_border_revenue,
        provider_cross_border_revenue_usd,
        withdrawal_paid_at,
        tms_transaction_date
    from {{ ref('int_contractor_withdrawals_fintech_margin') }}
    -- qualify to remove duplicates. duplicates are due to issues in operations (e.g. 1 withdrawals reconciled with 2 financial transactions
    qualify row_number() over (partition by transaction_id order by withdrawal_created_at asc) = 1
),

base_revenue as ( -- transaction early payout revenue
    select
        transaction_id,
        sum(revenue_in_local_currency) as revenue_local_currency,
        sum(revenue_in_usd) as revenue_usd
    from {{ ref('fact_revenues_base') }}
    where
        revenue_stream_id = 8 --earlyPayout
    group by all
),

repayment_rates as (
    select
        ft.repayment_id,
        ft.currency as transaction_currency,
        ft.transaction_type,
        pr.currency_rates
    from int_transactions as ft
        inner join {{ ref('stg_deel_public__repayments') }} as pr
            on ft.repayment_id = pr.repayment_id
    where
        -- repayment rates are only applicable for the contract -206, that has the FX transactions
        ft.contract_id = -206
        and ft.transaction_type = 'pay_out'
),

base_refunds as (
    select
        fi.amount,
        fi.amount_usd,
        fi.payment_amount,
        fi.payment_amount_usd,
        ft.transaction_id
    from {{ ref('int_fintech_refund_payin') }} as rp
        left join {{ ref('int_credit_notes') }} as fi
            on rp.invoice_id = fi.parent_invoice_id
        left join int_transactions as ft
            on fi.invoice_id = ft.invoice_id
    where
        rp.unique_invoice_filter
),

treasury_reconciliation as (
    select *
    from {{ ref('int_reconciliation_funding_transaction') }}
    where is_processed = true
),

base_repayment_rates as (
    select
        r.repayment_id,
        r.transaction_type,
        r.transaction_currency,
        f.value::string as fx_rate
    from repayment_rates as r,
        lateral flatten(input => parse_json(r.currency_rates):rates) as f
    where
        f.key = r.transaction_currency
),

base_contractors_balance as (
    select
        -- IDs
        cb.transaction_id,
        cb.profile_id,
        ft.contract_id,
        cb.advance_id,
        ft.repayment_id,
        fi.invoice_id,
        fi.parent_invoice_id,
        iff(
            substr(ft.item_id, 0, 19) = 'cross_border_refund',
            replace(replace(ft.item_id, 'cross_border_refund_swift_', ''), 'cross_border_refund_', ''),
            null
        ) as cross_border_refund_transaction_id,
        iff(
            ft.item_id ilike 'refund_cross_border_payment%',
            replace(ft.item_id, 'refund_cross_border_payment', ''),
            null
        ) as refund_cross_border_transaction_id,
        w.withdrawal_id,

        -- Strings
        cb.email,
        {{ generate_admin_link('user', 'cb.profile_id') }} as admin_link_to_profile,
        cb.transaction_type,
        cb.transaction_currency,
        cb.contract_contractor_type,
        fi.payment_method,
        ft.currency,
        w.purpose as withdrawal_purpose,
        w.status as withdrawal_status,

        -- Numerics
        fi.amount as invoice_amount,
        fi.amount_usd as invoice_amount_usd,
        fi.adjustment_vat_parent_lc as invoice_adjustment_vat,
        cb.amount_local_currency::number(30, 2) as amount_local_currency,
        cb.amount_usd::number(30, 2) as amount_usd,
        cb.cumulative_sum_amount_local_currency::number(30, 2) as cumulative_sum_amount_local_currency,
        cb.cumulative_sum_amount_usd::number(30, 2) as cumulative_sum_amount_usd,
        cb.deel_cumulative_sum_amount_local_currency::number(30, 2) as deel_cumulative_sum_amount_local_currency,
        cb.deel_cumulative_sum_amount_usd::number(30, 2) as deel_cumulative_sum_amount_usd,
        case
            when cumulative_sum_amount_local_currency < 0 then rank()
                over (partition by cb.profile_id, cb.transaction_currency, cb.cumulative_sum_amount_local_currency < 0 order by cb.created_at)
        end as negative_local_currency_balance_occurrence_counter,
        cb.consecutively_negative_balance_in_days,
        cb.blocked_for_days,
        w.settlement_amount as withdrawal_settlement_amount,

        -- Booleans
        (rank() over (partition by cb.profile_id, cb.transaction_currency order by cb.paid_at desc) = 1) as is_current_balance,
        row_number()
            over (
                partition by cb.profile_id, cb.transaction_currency, cb.paid_at::date
                order by
                    cb.paid_at desc,
                    cb.transaction_type desc,
                    abs(amount_local_currency) desc,
                    abs(cumulative_sum_amount_local_currency) asc,
                    cb.transaction_id desc
            )
        = 1 as is_eod_balance,
        cb.is_subledger_transaction,
        cb.is_contractor_blocked,
        cb.is_trading_company,
        cb.is_deel_internal,
        coalesce(ft.advance_id is not null or ft.repayment_id is not null, false) as is_deel_advance,
        cb.has_currently_active_contract,
        cb.currently_active_contract_oids, -- String field, but logically belongs here
        cb.transaction_type = 'pay_in' and (substr(ft.item_id, 0, 19) = 'cross_border_refund' or ft.item_id ilike 'refund_cross_border_payment%')
        and ft.contract_id in (-216, -218) as is_cross_border_refund,
        ft.card_transaction_id is not null as is_card_transaction,
        -- Timestamps
        cb.created_at,
        cb.paid_at,
        cb.profile_blocked_at,
        ft._fivetran_synced

    from int_contractor_balances_cumulative as cb
        left join int_transactions as ft
            on cb.transaction_id = ft.transaction_id
        left join int_fintech_child_invoices as fi
            on
                cb.transaction_id = fi.contractor_tx_id
                and cb.transaction_type = 'pay_in'
        left join fact_withdrawals as w
            on cb.transaction_id = w.transaction_id
),

base_deel_advance as (
    select
        cb.transaction_id,
        cb.advance_id,

        -- for each combination of transaction_type and contract_id the calculation to match is_amount_consistent is different
        -- contract_id 209 and 210: amount diff will be calculated separately for pay-in and pay-outs
        sum(cb.amount_local_currency) over (partition by cb.advance_id, cb.contract_id, cb.transaction_type) as advance_amount_209_210_local_currency,
        count(*) over (partition by cb.advance_id, cb.contract_id, cb.transaction_type) as advance_amount_209_210_count,

        -- contract 206: sum all pay-in and pay-out and them compare with advance fintech revenue
        sum(cb.amount_usd) over (partition by cb.advance_id, cb.contract_id) as advance_amount_206_usd,
        count(*) over (partition by cb.advance_id, cb.contract_id) as advance_amount_206_count,

        case
            when cb.transaction_type = 'pay_in' and cb.contract_id = -206 then 1
            when cb.transaction_type = 'pay_in' and cb.contract_id = -210 then 2
            when cb.transaction_type = 'pay_out' and cb.contract_id = -206 then 3
            when cb.transaction_type = 'pay_out' and cb.contract_id = -209 then 4
            when cb.transaction_type = 'pay_out' and cb.contract_id = -210 then 5
        end as advance_type_id,
        case
            when advance_type_id = 1 then 'lc_pair advance_in'
            when advance_type_id = 2 then 'pay_in deel advance'
            when advance_type_id = 3 then 'lc_pair advance_out'
            when advance_type_id = 4 then 'deel advanceFee'
            when advance_type_id = 5 then 'pay_out deel advance'
        end as transaction_subtype_deel_advance,
        case
            when advance_type_id in (1, 3) then (advance_amount_206_usd + da.fx_revenue_usd) / advance_amount_206_count
            when advance_type_id = 2 then (abs(advance_amount_209_210_local_currency) - da.advance_amount_lc) / advance_amount_209_210_count
            when advance_type_id = 4 and da.repayment_amount_usd >= da.discount_amount_usd
                then (abs(advance_amount_209_210_local_currency) - da.discount_amount_usd) / advance_amount_209_210_count
            when advance_type_id = 4 then (abs(advance_amount_209_210_local_currency) - da.repayment_amount_usd) / advance_amount_209_210_count /* these are cases when the contractor repaid less than advance fee, but repaid amount was more than 0*/
            when
                advance_type_id = 5
                then (abs(advance_amount_209_210_local_currency) - (da.repayment_amount_usd - da.discount_amount_usd)) / advance_amount_209_210_count
        end as advance_amount_diff,
        da.fx_revenue_usd as advance_fx_revenue,
        abs(advance_amount_diff) < 1 as is_amount_consistent

    from base_contractors_balance as cb
        left join int_deel_advances as da
            on cb.advance_id = da.advance_id

        left join base_repayment_rates as rr
            on
                cb.repayment_id = rr.repayment_id
                and cb.transaction_type = rr.transaction_type
                and cb.currency = rr.transaction_currency
    where
        cb.is_deel_advance = true
),

alviere_migration_pairing as (
    select
        profile_id as profile_id_check,
        sum(amount_usd) as amt_check,
        count(case when transaction_type = 'pay_in' then 1 end) as cnt_payins,
        count(case when transaction_type = 'pay_out' then 1 end) as cnt_payouts
    from base_contractors_balance
    where contract_id = -205 -- alviere migration
    group by all
),

final as (
    select
        -- IDs
        cb.transaction_id,
        cb.profile_id,
        ba.advance_id,
        cb.contract_id,
        cb.withdrawal_id,
        -- Strings
        cb.email,
        cb.admin_link_to_profile,
        cb.transaction_type,
        cb.transaction_currency,
        cb.contract_contractor_type,
        case
            when cb.transaction_type = 'pay_out' and cwm.transaction_id is not null then 'pay_out withdrawal'
            when cb.transaction_type = 'pay_out' and br.transaction_id = true then 'pay_out early payout revenue'
            when cb.transaction_type = 'pay_out' and cb.contract_id = -218 then 'payout client refund'
            when
                cb.transaction_type = 'pay_out' and cb.contract_id = -201
                and cb.withdrawal_purpose = 'contractor_payment' and cb.withdrawal_status not in ('paid', 'cancelled')
                then 'pay_out withdrawal not_paid_or_cancelled'
            when cb.transaction_type = 'pay_out' and cb.contract_id = -201 and cb.withdrawal_id is null then 'pay_out unretrievable withdrawal'
            when cb.transaction_type = 'pay_out' and cb.contract_id = -205 then 'pay_out alviere migration'
            when cb.transaction_type = 'pay_out' and cb.contract_id = -216 then 'pay_out manual deduction from contractor'
            when cb.transaction_type = 'pay_out' and cb.withdrawal_purpose = 'card_fee_recovery' and cb.withdrawal_status = 'paid'
                then 'pay_out nium card fee recovery'
            when cb.transaction_type = 'pay_in' and cb.invoice_id is not null then 'pay_in invoice'
            when cb.transaction_type = 'pay_in' and (r.deel_platform_id is not null or cb.contract_id = -231)
                then case when cb.is_card_transaction then 'pay_in deel card refund' else 'pay_in funding transaction' end
            when cb.transaction_type = 'pay_in' and cb.payment_method = 'internal' then 'pay_in deel shield'
            when cb.transaction_type = 'pay_in' and cb.is_cross_border_refund then 'pay_in cross border refund'
            when cb.transaction_type = 'pay_in' and cb.contract_id = -216 then 'pay_in refund to contractor'
            when cb.transaction_type = 'pay_in' and cb.contract_id = -205 then 'pay_in alviere migration'
            when cb.transaction_type = 'pay_in' and cb.profile_id = 27323 then 'pay_in commission microverse'
            when cb.is_deel_advance = true then ba.transaction_subtype_deel_advance
        end as transaction_subtype,
        -- Numerics
        cb.amount_local_currency,
        cb.amount_usd,
        cb.cumulative_sum_amount_local_currency,
        cb.cumulative_sum_amount_usd,
        cb.deel_cumulative_sum_amount_local_currency,
        cb.deel_cumulative_sum_amount_usd,
        cb.negative_local_currency_balance_occurrence_counter,
        cb.consecutively_negative_balance_in_days,
        cb.blocked_for_days,
        case
            when cb.transaction_type = 'pay_out' and cwm.transaction_id is not null then cb.amount_local_currency + cwm.initial_withdrawal_amount
            when cb.transaction_type = 'pay_in' and cb.invoice_id is not null then 0 /*there's a check for contractor balance transactions in the fintech_child_invoices. Forcing this check to be zero so it's not duplicated*/
            when cb.is_deel_advance = true then ba.advance_amount_diff
            when re.transaction_id is not null then cb.amount_local_currency - re.amount --client_refund
            when r.deel_platform_id is not null then cb.amount_usd - (r.usd_amount + r.fee) --funding_transaction
            when br.transaction_id is not null then cb.amount_usd + br.revenue_usd --early payout rev
            when cb.payment_method = 'internal' then cb.amount_local_currency - cb.invoice_amount --shield invoices
            when cb.is_cross_border_refund
                then cb.amount_local_currency - coalesce(cwb.provider_cross_border_revenue, cww.provider_cross_border_revenue) -- cross border refund
            when transaction_subtype ilike '%alviere%' then amp.amt_check -- alviere migration; total unmatched amount per profile
            when transaction_subtype = 'pay_out nium card fee recovery' then cb.amount_usd + cb.withdrawal_settlement_amount
        end as amount_diff,
        -- Booleans
        cb.is_current_balance,
        cb.is_eod_balance,
        cb.is_subledger_transaction,
        cb.is_contractor_blocked,
        cb.is_trading_company,
        cb.is_deel_internal,
        cb.has_currently_active_contract,
        cb.currently_active_contract_oids, -- String field, but logically belongs here
        coalesce(cb.payment_method = 'internal', false) as is_deel_shield,
        coalesce(br.transaction_id is not null, false) as is_early_payout_revenue,
        coalesce(r.deel_platform_id is not null, false) as is_funding_transaction,
        coalesce(re.transaction_id is not null, false) as is_payout_client_refund,
        coalesce(cb.invoice_id is not null, false) as is_invoice,
        coalesce(ba.advance_type_id is not null, false) as is_deel_advance,
        coalesce(cb.is_cross_border_refund and coalesce(cwb.transaction_id, cww.transaction_id) is not null, false) as is_payin_contractor_refund,
        iff(cb.transaction_type = 'pay_out', cwm.transaction_id is not null, false) as is_paired_margin_model,
        iff(transaction_subtype ilike '%alviere%', true, false) as is_alviere,
        iff(transaction_subtype = 'pay_out nium card fee recovery', true, false) as is_nium_card_fee,
        iff(transaction_subtype = 'pay_out withdrawal not_paid_or_cancelled', true, false) as is_withdrawal_status_not_paid_or_cancelled,
        coalesce(
            (is_alviere and amp.cnt_payins > 0 and amp.cnt_payouts > 0)
            or is_payout_client_refund
            or is_deel_shield
            or is_invoice
            or is_funding_transaction
            or cb.is_deel_advance
            or is_paired_margin_model
            or is_early_payout_revenue
            or is_payin_contractor_refund
            or is_nium_card_fee, false
        ) as is_paired_transaction,

        case
            when is_alviere then abs(amp.amt_check) < 1
            when is_deel_advance then abs(ba.advance_amount_diff) < 3 -- the amount comparison is less restrict for advances
            else abs(amount_diff) < 1
        end as is_amount_consistent,
        -- Dates

        -- Timestamps
        cb.created_at,
        cb.paid_at,
        case
            when transaction_subtype in ('pay_in funding transaction') then coalesce(r.transaction_created_at, cb.paid_at)
            when transaction_subtype in ('pay_out withdrawal') then coalesce(cwm.tms_transaction_date, cb.paid_at)
            else cb.paid_at
        end as accounting_transaction_at,
        cb.profile_blocked_at,
        cb._fivetran_synced

        -- Semi-structured data
    from base_contractors_balance as cb
        left join contractor_withdrawals_fintech_margin as cwm
            on
                cb.transaction_id = cwm.transaction_id
                and cb.transaction_type = 'pay_out'
        left join contractor_withdrawals_fintech_margin as cwb
            on
                cb.transaction_type = 'pay_in'
                and cb.cross_border_refund_transaction_id = cwb.transaction_id
        left join contractor_withdrawals_fintech_margin as cww
            on
                cb.transaction_type = 'pay_in'
                and cb.refund_cross_border_transaction_id = cww.withdrawal_id
        left join treasury_reconciliation as r
            on
                cb.transaction_type = 'pay_in'
                and cb.transaction_id = r.transaction_id -- transaction funding
        left join base_deel_advance as ba
            on cb.transaction_id = ba.transaction_id
        left join base_revenue as br
            on
                cb.transaction_id = br.transaction_id
                and cb.transaction_type = 'pay_out'
        left join base_refunds as re
            on
                cb.transaction_id = re.transaction_id
                and cb.transaction_type = 'pay_out'
        left join alviere_migration_pairing as amp
            on
                cb.profile_id = amp.profile_id_check
                and cb.contract_id = -205 -- alviere migration
)

select *
from final

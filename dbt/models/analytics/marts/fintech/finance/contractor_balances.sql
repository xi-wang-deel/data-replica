-- contractor_balances.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    unique_key = 'transaction_id',
    tags = ['hourly']
  )
}}

with contractor_profiles as (
    select
        contracts.worker_profile_id as contractor_profile_id,
        max(contractors_client.client_profile_id) is not null as is_contractor_client

    from {{ ref('fact_contracts_activity') }} as contracts --to be referenced to transformation when refactored
        left join {{ ref('stg_deel_public__contract') }} as contractors_client
            on contracts.worker_profile_id = contractors_client.client_profile_id
    where
        contracts.contract_type_main = 'ic'
        and contracts.is_active_on_date = true
    group by all
    having
        is_contractor_client = false
),

active_contracts as (
    select
        worker_profile_id as contractor_profile_id,
        listagg(distinct contract_oid, ', ') within group (order by contract_oid) as currently_active_contract_oids
    from {{ ref('int_contracts') }}
    where
        true
        and is_active_now
    group by 1
),

contractor_withdrawals_fintech_margin as ( -- fintech withdrawal data.
    select
        transaction_id,
        initial_withdrawal_amount_usd,
        provider_cross_border_revenue,
        provider_cross_border_revenue_usd,
        withdrawal_paid_at
    from {{ ref('contractor_withdrawals_fintech_margin') }}
    -- qualify to remove duplicates. duplicates are due to issues in operations (e.g. 1 withdrawals reconciled with 2 financial transactions
    qualify row_number() over (partition by transaction_id order by withdrawal_created_at asc) = 1
),

transaction_history as ( --base fact_transaction table excluding amount = 0 and negative profiles
    select
        t.transaction_id,
        t.profile_id,
        t.transaction_type,
        t.currency as transaction_currency,

        -- This logic is actually INCORRECT in general, as there are transactions that do not adhere to this!
        -- An example is currency conversion, contract_id: -206
        -- Transform amounts to negative if it's a pay_out:
        case when t.transaction_type = 'pay_out' then -1 * abs(t.amount) else abs(t.amount) end as amount_local_currency,
        case when t.transaction_type = 'pay_out' then -1 * t.amount_usd else t.amount_usd end as amount_usd,

        t.created_at,
        case
        -- in pay-out withdrawals transactions the moment the money leaves the account is not the fact_transaction created_at date.
        -- the date that we should consider to subtract from the balance is the withdrawal_paid_at date
            when c.transaction_id is not null then coalesce(c.withdrawal_paid_at, t.created_at)
            else t.created_at
        end as paid_at
    from {{ ref('int_transactions') }} as t
        left join contractor_withdrawals_fintech_margin as c
            on t.transaction_id = c.transaction_id
        left join {{ ref('withdrawals') }} as w
            on t.transaction_id = w.transaction_id
    where
        true
        and t.profile_id > 0
        and abs(t.amount) != 0
        and (not (t.contract_id = -201 and w.status in ('cancelled')) or w.status is null) --excluding cancelled transactions for contract_id -201
),

transaction_history_with_cumulative_sums as (
    select
        profile_id,
        transaction_id,
        transaction_type,
        transaction_currency,

        amount_local_currency,
        amount_usd,

        sum(
            amount_local_currency) over
        (partition by profile_id, transaction_currency order by paid_at) as cumulative_sum_amount_local_currency,
        cumulative_sum_amount_local_currency * amount_usd / amount_local_currency as cumulative_sum_amount_usd,

        created_at,
        paid_at
    from transaction_history
    group by 1, 2, 3, 4, 5, 6, 9, 10
),

cumulative_balances as (
    select
        -- IDs
        profile_id,
        transaction_id,

        -- Strings
        transaction_type,
        transaction_currency,

        -- Numerics
        amount_local_currency,
        amount_usd,

        cumulative_sum_amount_local_currency,
        cumulative_sum_amount_usd,

        case
            when cumulative_sum_amount_local_currency < 0
                then rank() over (partition by profile_id, transaction_currency, cumulative_sum_amount_local_currency < 0 order by paid_at)
        end as negative_local_currency_balance_occurrence_counter,

        -- Booleans
        (rank() over (partition by profile_id, transaction_currency order by paid_at desc) = 1) as is_current_balance,

        -- Dates

        -- Timestamps
        created_at,
        paid_at
    from transaction_history_with_cumulative_sums
),

-- The below CTEs are needed to create a counter for consecutive negative balances in terms of days.
-- We need to answer the question: How many consecutive days passed with a negative balance for a contractor for a specific currency?
-- Current business need is to track 14 days or more, but this solution will ensure that any number of days can be used.
contractor_balances_ranking as (
    select
        profile_id,
        transaction_id,
        transaction_type,
        transaction_currency,

        amount_local_currency,
        amount_usd,

        cumulative_sum_amount_local_currency,
        cumulative_sum_amount_usd,

        negative_local_currency_balance_occurrence_counter,

        is_current_balance,

        created_at,
        paid_at,

        -- HELPER FIELDS
        -- Introduce ranking helper ranking logic
        row_number() over (partition by profile_id, transaction_currency order by transaction_id) as rn1,
        row_number()
            over (partition by profile_id, transaction_currency, negative_local_currency_balance_occurrence_counter is null order by transaction_id)
            as rn2
    from cumulative_balances
),

-- Introduce groups for each consecutive block of days with negative currencies
contractor_balances_with_grouped_transactions as (
    select
        profile_id,
        transaction_id,
        transaction_type,
        transaction_currency,

        amount_local_currency,
        amount_usd,

        cumulative_sum_amount_local_currency,
        cumulative_sum_amount_usd,

        negative_local_currency_balance_occurrence_counter,

        is_current_balance,

        created_at,
        paid_at,

        -- HELPER FIELDS
        -- This introduces a "group ID" for each chunk of consecutive records with same currency balance sign (+ or -)
        -- It's a pretty witty trick ;)
        rn1 - rn2 as group_id,

        -- Row number within each groups
        case
            when negative_local_currency_balance_occurrence_counter is not null
                then row_number() over (partition by profile_id, transaction_currency, group_id order by transaction_id)
        end as group_row_number,

        -- Timestamp from the next transaction, or current timestamp if it's the last transaction
        -- For negative balances
        coalesce(
            case
                when negative_local_currency_balance_occurrence_counter is not null
                    then lead(created_at) over (partition by profile_id, transaction_currency order by transaction_id)
            end,
            current_timestamp()
        ) as lead_for_negative_created_at,

        -- Calculate the difference (measured in days) between the consecutive transactions
        datediff('day', created_at, lead_for_negative_created_at) as difference_for_negative_in_days
    from contractor_balances_ranking
),

contractor_balances_with_consecutive_negative_balance_counter as (
    select
        profile_id,
        transaction_id,
        transaction_type,
        transaction_currency,

        amount_local_currency,
        amount_usd,

        cumulative_sum_amount_local_currency,
        cumulative_sum_amount_usd,

        negative_local_currency_balance_occurrence_counter,

        is_current_balance,

        created_at,
        paid_at,

        -- HELPER FIELDS
        -- Sum all over the differences within each group to get since how many days the balance is negative
        -- but only sum if the local currency balance is negative
        case
            when negative_local_currency_balance_occurrence_counter is not null
                then sum(difference_for_negative_in_days) over (partition by profile_id, transaction_currency, group_id order by paid_at)
        end as consecutively_negative_balance_in_days
    from contractor_balances_with_grouped_transactions
),

treasury_reconciliations as ( -- reconciled treasury financial transactions
    select
        r.deel_platform_id,
        r.deel_platform_type,
        t.direction,
        sum(iff(t.direction = 'INCOMING', t.usd_amount, t.usd_amount * -1)) as usd_amount,
        sum(iff(t.direction = 'INCOMING', t.fee * t.usd_amount / t.amount, t.fee * t.usd_amount / t.amount * -1)) as usd_fee,
        sum(iff(t.direction = 'INCOMING', t.amount, t.amount * -1)) as amount,
        sum(iff(t.direction = 'INCOMING', t.fee, t.fee * -1)) as fee
    from {{ ref('int_treasury_transactions') }} as t
        left join {{ ref('int_treasury_reconciliations') }} as r
            on t.reconciliation_id = r.reconciliation_id
    where
        r.is_reconciled = true
    group by all
),

base_revenue as ( -- transaction early payout revenue
    select
        revenue_local_currency,
        revenue_usd,
        currency,
        transaction_id,
        revenue_date,
        profile_id
    from {{ ref('transactional_revenue') }}
    where
        revenue_stream_id = 8 --earlyPayout
),

base_cards as (
    select
        c.card_transaction_id,
        c.contractor_id,
        c.transaction_currency,
        c.status,
        c.transaction_amount,
        t.transaction_id

    from {{ ref('int_deel_card_transactions') }} as c
        inner join {{ ref('int_transactions') }} as t --to be referenced to transformation
            on c.card_transaction_id = t.deel_card_tx_id
),

repayment_rates as (
    select
        ft.repayment_id,
        ft.currency as transaction_currency,
        ft.transaction_type,
        pr.currency_rates
    from {{ ref('int_transactions') }} as ft
        inner join {{ ref('stg_deel_public__repayments') }} as pr
            on ft.repayment_id = pr.repayment_id
    where
        -- repayment rates are only applicable for the contract -206, that has the FX transactions
        ft.contract_id = -206
        and ft.transaction_type = 'pay_out'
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

coalesce_repayments as (
    select
        advance_id,
        repayment_id
    from {{ ref('int_transactions') }}
    where
        advance_id is not null
        and repayment_id is not null
    group by all
    qualify
    /* only 1 case where a repayment_id has 2 advance_id, this needs to be fixed */
        count(*) over (partition by repayment_id) = 1
),

base_refunds as (
    select
        fi.amount,
        fi.amount_usd,
        fi.payment_amount,
        fi.payment_amount_usd,
        ft.transaction_id
    from {{ ref('fintech_margin_refund_payin') }} as rp
        left join {{ ref('base_invoices') }} as fi
            on rp.invoice_id = fi.parent_invoice_id
        left join {{ ref('int_transactions') }} as ft
            on fi.invoice_id = ft.invoice_id
),

base_contractors_balance as (
    select
        -- IDs
        cb.transaction_id,
        cb.profile_id,
        ft.contract_id,
        coalesce(ft.advance_id, cr.advance_id) as advance_id,
        ft.repayment_id,
        fi.invoice_id,
        fi.parent_invoice_id,
        iff(
            substr(ft.item_id, 0, 19) = 'cross_border_refund',
            replace(replace(ft.item_id, 'cross_border_refund_swift_', ''), 'cross_border_refund_', ''),
            null
        ) as cross_border_refund_transaction_id,
        -- Strings
        dp.email,
        {{ generate_admin_link('user', 'cb.profile_id') }} as admin_link_to_profile,
        cb.transaction_type,
        cb.transaction_currency,
        fi.payment_method,

        -- Numerics
        fi.amount as invoice_amount,
        fi.amount_usd as invoice_amount_usd,
        fi.adjustment_vat as invoice_adjustment_vat,
        cb.amount_local_currency::number(30, 2) as amount_local_currency,
        cb.amount_usd::number(30, 2) as amount_usd,
        cb.cumulative_sum_amount_local_currency::number(30, 2) as cumulative_sum_amount_local_currency,
        cb.cumulative_sum_amount_usd::number(30, 2) as cumulative_sum_amount_usd,
        case
            when cumulative_sum_amount_local_currency < 0 then rank()
                over (partition by cb.profile_id, cb.transaction_currency, cb.cumulative_sum_amount_local_currency < 0 order by cb.created_at)
        end as negative_local_currency_balance_occurrence_counter,
        cb.consecutively_negative_balance_in_days,
        datediff('day', dp.profile_blocked_at, current_timestamp()) as blocked_for_days,

        -- Booleans
        (rank() over (partition by cb.profile_id, cb.transaction_currency order by cb.created_at desc) = 1) as is_current_balance,
        row_number()
            over (partition by cb.profile_id, cb.paid_at::date order by cb.paid_at desc, abs(cumulative_sum_amount_local_currency) asc)
        = 1 as is_eod_balance,
        dp.is_contractor_blocked,
        do.is_trading_company,
        do.name = 'Deel HQ' as is_deel_internal,
        coalesce(ft.advance_id is not null or ft.repayment_id is not null, false) as is_deel_advance,
        iff(ac.contractor_profile_id is not null, true, false) as has_currently_active_contract,
        ac.currently_active_contract_oids, -- String field, but logically belongs here
        substr(ft.item_id, 0, 19) = 'cross_border_refund' and ft.contract_id = -216 and cb.transaction_type = 'pay_in' as is_cross_border_refund,
        -- Timestamps
        cb.created_at,
        cb.paid_at,
        dp.profile_blocked_at

    from contractor_balances_with_consecutive_negative_balance_counter as cb
        inner join contractor_profiles as cpl
            on cb.profile_id = cpl.contractor_profile_id
        left join {{ ref('int_profile') }} as dp
            on cb.profile_id = dp.profile_id
        left join {{ ref('dim_organization') }} as do --to be referenced to transformation
            on dp.last_organization_id = do.organization_id
        left join active_contracts as ac
            on cb.profile_id = ac.contractor_profile_id
        left join {{ ref('int_transactions') }} as ft
            on cb.transaction_id = ft.transaction_id
        left join coalesce_repayments as cr
            on ft.repayment_id = cr.repayment_id
        left join {{ ref('int_fintech_child_invoices') }} as fi
            on
                cb.transaction_id = fi.contractor_tx_id
                and cb.transaction_type = 'pay_in'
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
        end as transaction_subtype,
        case
            when advance_type_id in (1, 3) then (advance_amount_206_usd + da.fx_revenue_usd) / advance_amount_206_count
            when advance_type_id = 2 then (abs(advance_amount_209_210_local_currency) - da.advance_amount_lc) / advance_amount_209_210_count
            when advance_type_id = 4 then (abs(advance_amount_209_210_local_currency) - da.discount_amount_usd) / advance_amount_209_210_count
            when
                advance_type_id = 5
                then (abs(advance_amount_209_210_local_currency) - (da.repayment_amount_usd - da.discount_amount_usd)) / advance_amount_209_210_count
        end as advance_amount_diff,
        da.fx_revenue_usd as advance_fx_revenue,
        abs(advance_amount_diff) < 1 as is_amount_consistent

    from base_contractors_balance as cb
        left join {{ ref('int_deel_advances') }} as da
            on cb.advance_id = da.advance_id
        left join {{ ref('int_transactions') }} as ft --only used to join repayment rates
            on cb.transaction_id = ft.transaction_id
        left join base_repayment_rates as rr
            on
                ft.repayment_id = rr.repayment_id
                and ft.transaction_type = rr.transaction_type
                and ft.currency = rr.transaction_currency
    where
        cb.is_deel_advance = true
),

final as (
    select
        -- IDs
        cb.transaction_id,
        cb.profile_id,
        ba.advance_id,
        cb.contract_id,
        -- Strings
        cb.email,
        cb.admin_link_to_profile,
        cb.transaction_type,
        cb.transaction_currency,
        case
            when cb.transaction_type = 'pay_out' and cwm.transaction_id is not null then 'pay_out withdrawal'
            when cb.transaction_type = 'pay_out' and br.transaction_id = true then 'pay_out early payout revenue'
            when cb.transaction_type = 'pay_out' and re.transaction_id = true then 'payout client refund'
            when cb.transaction_type = 'pay_in' and cb.invoice_id is not null then 'pay_in invoice'
            when cb.transaction_type = 'pay_in' and bc.transaction_id is not null then 'pay_in deel cards'
            when cb.transaction_type = 'pay_in' and (r.deel_platform_id is not null or cb.contract_id = -231) then 'pay_in funding transaction'
            when cb.transaction_type = 'pay_in' and cb.payment_method = 'internal' then 'pay_in deel shield'
            when cb.transaction_type = 'pay_in' and cb.is_cross_border_refund then 'pay_in cross border refund'
            when cb.transaction_type = 'pay_in' and cb.contract_id = -216 then 'pay_in refund to contractor'
            when cb.is_deel_advance = true then ba.transaction_subtype
        end as transaction_subtype,
        -- Numerics
        cb.amount_local_currency,
        cb.amount_usd,
        cb.cumulative_sum_amount_local_currency,
        cb.cumulative_sum_amount_usd,
        cb.negative_local_currency_balance_occurrence_counter,
        cb.consecutively_negative_balance_in_days,
        cb.blocked_for_days,
        case
            when cb.transaction_type = 'pay_out' and cwm.transaction_id is not null then cb.amount_usd + cwm.initial_withdrawal_amount_usd
            when
                cb.transaction_type = 'pay_in' and cb.invoice_id is not null
                then cb.amount_local_currency - (cb.invoice_amount + cb.invoice_adjustment_vat)
            when cb.is_deel_advance = true then ba.advance_amount_diff
            when re.transaction_id is not null then cb.amount_local_currency - re.amount --client_refund
            when bc.transaction_id is not null then cb.amount_local_currency - bc.transaction_amount --payin_card
            when r.deel_platform_id is not null then cb.amount_usd - (r.usd_amount + r.fee) --funding_transaction
            when br.transaction_id is not null then cb.amount_usd + br.revenue_usd --early payout rev
            when cb.payment_method = 'internal' then cb.amount_local_currency - cb.invoice_amount --shield invoices
            when cb.is_cross_border_refund then cb.amount_local_currency - cwb.provider_cross_border_revenue -- cross border refund
        end as amount_diff,
        -- Booleans
        cb.is_current_balance,
        cb.is_eod_balance,
        cb.is_contractor_blocked,
        cb.is_trading_company,
        cb.is_deel_internal,
        cb.has_currently_active_contract,
        cb.currently_active_contract_oids, -- String field, but logically belongs here
        coalesce(cb.payment_method = 'internal', false) as is_deel_shield,
        coalesce(br.transaction_id is not null, false) as is_early_payout_revenue,
        coalesce(r.deel_platform_id is not null, false) as is_funding_transaction,
        coalesce(bc.transaction_id is not null, false) as is_payin_card,
        coalesce(re.transaction_id is not null, false) as is_payout_client_refund,
        coalesce(cb.invoice_id is not null, false) as is_invoice,
        coalesce(ba.advance_type_id is not null, false) as is_deel_advance,
        coalesce(cb.is_cross_border_refund and cwb.transaction_id is not null, false) as is_payin_contractor_refund,
        iff(cb.transaction_type = 'pay_out', cwm.transaction_id is not null, false) as is_paired_margin_model,
        coalesce(
            is_payout_client_refund
            or is_deel_shield
            or is_payin_card
            or is_invoice
            or is_funding_transaction
            or cb.is_deel_advance
            or is_paired_margin_model
            or is_early_payout_revenue
            or is_payin_contractor_refund, false
        ) as is_paired_transaction,

        case
            when is_deel_advance then abs(ba.advance_amount_diff) < 3 -- the amount comparison is less restrict for advances
            else abs(amount_diff) < 1
        end as is_amount_consistent,

        -- Dates

        -- Timestamps
        cb.created_at,
        cb.paid_at,
        cb.profile_blocked_at

        -- Semi-structured data
    from base_contractors_balance as cb
        left join contractor_withdrawals_fintech_margin as cwm
            on
                cb.transaction_id = cwm.transaction_id
                and cb.transaction_type = 'pay_out'
        left join contractor_withdrawals_fintech_margin as cwb
            on
                cb.cross_border_refund_transaction_id = cwb.transaction_id
                and cb.transaction_type = 'pay_in'
        left join treasury_reconciliations as r
            on
                cb.transaction_type = 'pay_in'
                and cb.transaction_id = (r.deel_platform_id - 1) -- transaction funding
                and r.deel_platform_type = 'Transaction'
                and r.direction = 'INCOMING'
        left join base_deel_advance as ba
            on cb.transaction_id = ba.transaction_id
        left join base_revenue as br
            on
                cb.transaction_id = br.transaction_id
                and cb.profile_id = br.profile_id
                and cb.transaction_type = 'pay_out'
        left join base_cards as bc
            on
                cb.transaction_id = bc.transaction_id
                and cb.transaction_type = 'pay_in'
        left join base_refunds as re
            on
                cb.transaction_id = re.transaction_id
                and cb.transaction_type = 'pay_out'
)

select *
from final

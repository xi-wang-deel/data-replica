-- int_fintech_refund_payin

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with base_invoices as (
    select
        *,
        profile_id as client_profile_id
    from {{ ref('int_refund_statements') }}
    where
        status = 'paid'
),

int_child_invoices as (
    select *
    from {{ ref('int_child_invoices') }}
),

payin_revenues as (
    select
        coalesce(bi.parent_invoice_id, fr.invoice_id) as parent_invoice_id,
        sum(iff(fr.revenue_stream_id = 16, fr.revenue_in_local_currency, 0)) as fx_payin_spread,
        sum(iff(fr.revenue_stream_id = 16, fr.revenue_in_usd, 0)) as fx_payin_spread_usd,
        sum(iff(fr.revenue_category = 'Fintech invoice', fr.revenue_in_local_currency, 0)) as fintech_revenue,
        sum(iff(fr.revenue_category = 'Fintech invoice', fr.revenue_in_usd, 0)) as fintech_revenue_usd
    from {{ ref('fact_revenues_base') }} as fr
        left join int_child_invoices as bi
            on fr.invoice_id = bi.invoice_id
    where fr.revenue_category = 'Fintech invoice' or fr.revenue_stream_id in (5, 29)
    group by all
),

base_refund as (
    select
        ft.invoice_id,
        ft.transaction_type,
        ft.transaction_id,
        w.payment_method,
        w.settlement_amount,
        round(w.settlement_amount / w.conversion_rate, 2) as settlement_amount_usd,
        w.withdrawal_id,
        w.withdrawal_amount_usd,
        w.transaction_amount

    from {{ ref('int_transactions') }} as ft
        left join {{ ref('fact_withdrawals') }} as w
            on w.transaction_id::string = ft.transaction_id::string
    where
        w.purpose in ('client_refund')
),

credit_notes as (
    select
        parent_invoice_id,
        sum(amount) as amount,
        sum(amount_usd) as amount_usd
    from {{ ref('int_fintech_credit_notes') }}
    group by all
),

tms_base as (
    select
        r.deel_platform_id,
        r.deel_platform_type,
        sum(iff(t.direction = 'INCOMING', t.amount, 0)) as base_tms_cashin,
        sum(iff(t.direction = 'INCOMING', t.usd_amount, 0)) as base_tms_cashin_usd,
        sum(iff(t.direction = 'OUTGOING', t.amount * -1, 0)) as base_tms_cashout,
        sum(iff(t.direction = 'OUTGOING', t.usd_amount * -1, 0)) as base_tms_cashout_usd,
        sum(iff(t.direction = 'INCOMING', t.amount, t.amount * -1)) as base_net_tms_cashout,
        sum(iff(t.direction = 'INCOMING', t.usd_amount, t.usd_amount * -1)) as base_net_tms_cashout_usd,
        sum(t.fee) as base_total_fees,
        array_agg(distinct t.financial_account_id)[0] as financial_account_id,
        array_agg(distinct t.financial_transaction_id)[0] as financial_transaction_id,
        array_agg(distinct r.netsuite_journal_entry_id)[0] as netsuite_journal_entry_id,
        array_agg(distinct t.provider)[0]::string as provider,
        array_agg(distinct a.name)[0]::string as name,
        array_agg(distinct a.currency_code)[0]::string as currency_code,
        array_agg(distinct t.reconciliation_id)[0] as reconciliation_id,
        count(r.reconciliation_id) as count_reconciliations,
        sum(iff(t.direction = 'INCOMING', 1, 0)) > 0 as has_incoming_transaction

    from {{ ref('int_treasury_transactions') }} as t
        left join {{ ref('int_treasury_reconciliations') }} as r
            on t.reconciliation_id = r.reconciliation_id
        left join {{ ref('int_treasury_account') }} as a
            on t.financial_account_id = a.financial_account_id
    where
        r.deel_platform_type in ('Withdrawal', 'ClientRefund')
        and r.is_processed = true
    group by all
),

base_client_balance_transactions as (
    select
        adjusted_item_id as invoice_id,
        array_agg(distinct currency) as client_balance_currency_array,
        client_balance_currency_array[0]::string as client_balance_currency,
        sum(iff(type = 'DEPOSIT_REFUND', amount_usd, 0)) as invoice_deposit_refund_from_client_balance_usd,
        sum(iff(type = 'DEPOSIT_REFUND', amount, 0)) as invoice_deposit_refund_from_client_balance,
        sum(iff(type = 'REFUND', amount_usd, 0)) as invoice_refund_from_client_balance_usd,
        sum(iff(type = 'REFUND', amount, 0)) as invoice_refund_from_client_balance,
        sum(iff(type = 'MANUAL_ADJUSTMENT', amount_usd, 0)) as invoice_adjustment_from_client_balance_usd,
        sum(iff(type = 'MANUAL_ADJUSTMENT', amount, 0)) as invoice_adjustment_from_client_balance

    from {{ ref('int_client_balance_transactions') }}
    where
        type in ('DEPOSIT_REFUND', 'REFUND', 'MANUAL_ADJUSTMENT')
        and cancelled_at is null
    group by all
),

base_invoices_refunds as (
    select
        i.invoice_id,
        i.invoice_oid,
        i.client_profile_id,
        i.organization_id,
        coalesce(tms_withdrawal.financial_account_id, tms_client_refund.financial_account_id) as financial_account_id,
        coalesce(tms_withdrawal.financial_transaction_id, tms_client_refund.financial_transaction_id) as financial_transaction_id,
        coalesce(tms_withdrawal.netsuite_journal_entry_id, tms_client_refund.netsuite_journal_entry_id) as netsuite_journal_entry_id,
        coalesce(tms_withdrawal.reconciliation_id, tms_client_refund.reconciliation_id) as reconciliation_id,
        rf.withdrawal_id,
        rf.transaction_id,
        coalesce(tms_withdrawal.deel_platform_type, tms_client_refund.deel_platform_type) as deel_platform_type,
        i.payment_method,
        i.status,
        i.type,
        coalesce(tms_withdrawal.name, tms_client_refund.name) as name,
        coalesce(tms_withdrawal.provider, tms_client_refund.provider) as provider,
        i.currency,
        i.payment_currency,
        i.amount,
        i.amount_usd,
        i.payment_amount,
        i.payment_amount_usd,
        div0(i.payment_amount_usd, i.payment_amount) as invoice_fx_ratio,
        i.deel_fee,
        i.deel_fee * invoice_fx_ratio as deel_fee_usd,
        i.fee,
        i.fee * invoice_fx_ratio as fee_usd,
        i.is_parent_invoice,
        i.issued_at,
        i.paid_at,
        i._fivetran_synced,
        coalesce(bc.invoice_deposit_refund_from_client_balance_usd, 0) as deposit_refund_from_client_balance_usd,
        coalesce(bc.invoice_deposit_refund_from_client_balance, 0) as deposit_refund_from_client_balance,
        coalesce(bc.invoice_refund_from_client_balance_usd, 0) as refund_from_client_balance_usd,
        coalesce(bc.invoice_refund_from_client_balance, 0) as refund_from_client_balance,
        coalesce(bc.invoice_adjustment_from_client_balance_usd, 0) as adjustment_from_client_balance_usd,
        coalesce(bc.invoice_adjustment_from_client_balance, 0) as adjustment_from_client_balance,
        bc.client_balance_currency_array,
        bc.client_balance_currency,
        coalesce(tms_withdrawal.currency_code, tms_client_refund.currency_code) as tms_currency,
        i.payment_amount
        + (deposit_refund_from_client_balance + refund_from_client_balance + adjustment_from_client_balance) as net_payment_amount,
        net_payment_amount * invoice_fx_ratio as net_payment_amount_usd,
        coalesce(tms_withdrawal.base_total_fees, tms_client_refund.base_total_fees) as total_fees,
        coalesce(tms_withdrawal.base_tms_cashin, tms_client_refund.base_tms_cashin) as tms_cashin,
        coalesce(tms_withdrawal.base_tms_cashin_usd, tms_client_refund.base_tms_cashin_usd) as tms_cashin_usd,
        coalesce(tms_withdrawal.base_tms_cashout, tms_client_refund.base_tms_cashout) as tms_cashout,
        coalesce(tms_withdrawal.base_tms_cashout_usd, tms_client_refund.base_tms_cashout_usd) as tms_cashout_usd,
        coalesce(tms_withdrawal.base_net_tms_cashout, tms_client_refund.base_net_tms_cashout) as net_tms_cashout,
        coalesce(tms_withdrawal.base_net_tms_cashout_usd, tms_client_refund.base_net_tms_cashout_usd) as net_tms_cashout_usd,
        bc.invoice_id is not null as is_client_balance_transaction,
        case
            when i.payment_method = 'client_balance' or is_client_balance_transaction then bc.client_balance_currency
            else tms_currency
        end as account_currency,
        rf.transaction_type,
        case
            when is_client_balance_transaction then 'client_balance'
            when tms_withdrawal.deel_platform_type = 'Withdrawal' then 'direct_refund'
            when tms_client_refund.deel_platform_type = 'ClientRefund' then 'direct_refund_no_withdrawal'
        end as refund_source,
        coalesce(
            tms_withdrawal.base_net_tms_cashout_usd / nullif(tms_withdrawal.base_net_tms_cashout, 0),
            tms_client_refund.base_net_tms_cashout_usd / nullif(tms_client_refund.base_net_tms_cashout, 0),
            i.payment_amount_usd / i.payment_amount
        ) as tms_fx_rate,
        coalesce(tms_withdrawal.base_total_fees, tms_client_refund.base_total_fees) * coalesce(tms_fx_rate, 0) as total_fees_usd,
        rf.settlement_amount,
        rf.settlement_amount_usd,
        case
            when is_client_balance_transaction
                then
                    bc.client_balance_currency = i.payment_currency
                    or (
                        i.payment_currency = 'USDC'
                        and bc.client_balance_currency = 'USD'
                        and i.payment_method = 'client_balance'
                        and abs(i.payment_amount - i.payment_amount_usd) < 1
                    )
            else coalesce(account_currency = i.payment_currency and tms_currency = i.payment_currency, false)
        end as is_currency_consistent,
        coalesce(tms_withdrawal.has_incoming_transaction or tms_client_refund.has_incoming_transaction, false) as has_incoming_transaction,
        iff(tms_withdrawal.financial_account_id is not null or tms_client_refund.financial_account_id is not null, true, false)
            as is_paired_tms_transaction

    from base_invoices as i
        left join base_client_balance_transactions as bc
            on i.invoice_id::text = bc.invoice_id::text
        left join base_refund as rf
            on
                rf.invoice_id::text = i.invoice_id::text
                and rf.transaction_type = 'pay_out'
        left join tms_base as tms_withdrawal
            on
                rf.withdrawal_id = tms_withdrawal.deel_platform_id
                and tms_withdrawal.deel_platform_type = 'Withdrawal'
        left join tms_base as tms_client_refund
            on
                i.invoice_id = tms_client_refund.deel_platform_id
                and tms_client_refund.deel_platform_type = 'ClientRefund'

),

base_invoices_refunds_joined as (
    select
    -- IDs
        i.invoice_id,
        i.invoice_oid,
        i.client_profile_id,
        i.organization_id,
        i.financial_account_id,
        i.financial_transaction_id,
        i.netsuite_journal_entry_id,
        i.reconciliation_id,
        i.withdrawal_id,
        i.transaction_id,
        -- Strings
        i.deel_platform_type,
        i.payment_method,
        i.status,
        i.type,
        i.name,
        i.provider,
        i.currency,
        i.client_balance_currency,
        i.client_balance_currency_array,
        i.payment_currency,
        i.tms_currency,
        i.account_currency,
        i.transaction_type,
        i.refund_source,
        -- Numerics
        i.tms_fx_rate,
        i.settlement_amount,
        i.settlement_amount_usd,
        i.amount,
        i.amount_usd,
        i.payment_amount,
        i.payment_amount_usd,
        i.fee,
        i.fee_usd,
        coalesce(r.fx_payin_spread, 0) as fx_payin_spread,
        coalesce(r.fx_payin_spread_usd, 0) as fx_payin_spread_usd,
        coalesce(r.fintech_revenue, 0) + coalesce(i.fee, 0) as fintech_revenue,
        coalesce(r.fintech_revenue_usd, 0) + coalesce(i.fee_usd, 0) as fintech_revenue_usd,
        round((i.payment_amount - i.amount - i.fee - coalesce(r.fintech_revenue, 0)), 2) as fintech_revenue_reconciliation,
        round((i.payment_amount_usd - i.amount_usd - i.fee_usd - coalesce(r.fintech_revenue_usd, 0)), 2)
            as fintech_revenue_reconciliation_usd,
        i.deposit_refund_from_client_balance_usd,
        i.deposit_refund_from_client_balance,
        i.refund_from_client_balance_usd,
        i.refund_from_client_balance,
        i.adjustment_from_client_balance_usd,
        i.adjustment_from_client_balance,
        i.net_payment_amount,
        i.net_payment_amount_usd,
        i.total_fees,
        i.total_fees_usd,
        i.tms_cashin,
        i.tms_cashin_usd,
        i.tms_cashout,
        i.tms_cashout_usd,
        i.net_tms_cashout,
        i.net_tms_cashout_usd,

        coalesce(r.fintech_revenue, 0) - coalesce(i.total_fees, 0) as fintech_margin,
        coalesce(r.fintech_revenue_usd, 0)
        - coalesce(i.total_fees, 0) * i.tms_fx_rate as fintech_margin_usd,
        round(
            i.payment_amount
            - coalesce(cn.amount, 0)
            - coalesce(i.fee, 0), 2
        ) as credit_note_amount_diff_lc,
        case
            when i.is_currency_consistent then credit_note_amount_diff_lc * i.tms_fx_rate
            else round(
                i.payment_amount_usd
                - coalesce(cn.amount_usd, 0)
                - coalesce(i.fee_usd, 0), 2
            )
        end as credit_note_amount_diff_usd,

        -- Booleans
        i.is_paired_tms_transaction,
        coalesce(i.is_client_balance_transaction, false) as is_paired_client_balance,
        i.is_paired_tms_transaction or is_paired_client_balance as is_paired,
        i.is_currency_consistent,
        i.has_incoming_transaction,
        coalesce((i.refund_from_client_balance + i.deposit_refund_from_client_balance) > 0 and i.net_tms_cashout < 0, false) as is_possible_double_refund, /*if the invoice was both (i) refunded through TMS and (ii) sent to the client balance - it's a sceneraio where deel could have double paid the same refund statement*/

        -- Dates
        i.issued_at,
        i.paid_at,

        -- Timestamps
        i._fivetran_synced
        -- Semi-structured data
    from base_invoices_refunds as i
        left join payin_revenues as r
            on i.invoice_id = r.parent_invoice_id
        left join credit_notes as cn
            on i.invoice_id = cn.parent_invoice_id
),

final as (
    select
    -- IDs
        {{ dbt_utils.generate_surrogate_key(['invoice_id','organization_id','financial_account_id',
                                    'reconciliation_id', 'deel_platform_type', 'account_currency']) }} as payin_refund_id,
        invoice_id,
        invoice_oid,
        client_profile_id,
        organization_id,
        financial_account_id,
        financial_transaction_id,
        netsuite_journal_entry_id,
        reconciliation_id,
        withdrawal_id,
        transaction_id,
        -- Strings
        deel_platform_type,
        payment_method,
        status,
        type,
        name,
        provider,
        currency,
        payment_currency,
        tms_currency,
        account_currency,
        transaction_type,
        refund_source,
        client_balance_currency,
        -- Numerics
        tms_fx_rate,
        settlement_amount,
        settlement_amount_usd,
        amount,
        amount_usd,
        payment_amount,
        payment_amount_usd,
        fee,
        fee_usd,
        fx_payin_spread,
        fx_payin_spread_usd,
        fintech_revenue,
        fintech_revenue_usd,
        fintech_revenue_reconciliation,
        fintech_revenue_reconciliation_usd,
        deposit_refund_from_client_balance_usd,
        deposit_refund_from_client_balance,
        refund_from_client_balance_usd,
        refund_from_client_balance,
        adjustment_from_client_balance,
        adjustment_from_client_balance_usd,
        net_payment_amount,
        net_payment_amount_usd,
        total_fees,
        total_fees_usd,
        tms_cashin,
        tms_cashin_usd,
        tms_cashout,
        tms_cashout_usd,
        net_tms_cashout,
        net_tms_cashout_usd,
        fintech_margin,
        fintech_margin_usd,
        /* Calculates the absolute percentage difference between net payment, TMS cashout, and fees.*/
        round(
            abs(
                (net_payment_amount_usd - coalesce(net_tms_cashout_usd, 0) - coalesce(total_fees_usd, 0)) / nullif(net_payment_amount_usd, 0)
            ),
            2
        ) as net_payment_minus_tms_cashout_minus_fees_usd,
        /* Computes the net amount after subtracting TMS cashout and fees from net payment. */
        round((net_payment_amount_usd - coalesce(net_tms_cashout_usd, 0) - coalesce(total_fees_usd, 0)), 2)
            as net_payment_minus_tms_cashout_minus_fees_usd_amount,
        case
            when is_currency_consistent = true then 0
            when
                net_payment_minus_tms_cashout_minus_fees_usd
                < 0.02
                then net_payment_minus_tms_cashout_minus_fees_usd_amount
            else 0
        end as fx_impact_payment_diff_currency_2prc_lc,
        case
            when is_currency_consistent = true then 0
            when
                net_payment_minus_tms_cashout_minus_fees_usd
                < 0.02
                then net_payment_minus_tms_cashout_minus_fees_usd_amount
            else 0
        end as fx_impact_payment_diff_currency_2prc_usd,
        /* Support fields for reconciliation, not present in the final model */
        round(
            net_payment_amount
            - coalesce(net_tms_cashout, 0)
            - coalesce(total_fees, 0)
            - coalesce(fx_impact_payment_diff_currency_2prc_lc, 0),
            2
        ) as fintech_cost_reconciliation_lc_calc,
        round(
            net_payment_amount_usd
            - coalesce(net_tms_cashout_usd, 0)
            - coalesce(total_fees_usd, 0)
            - coalesce(fx_impact_payment_diff_currency_2prc_usd, 0),
            2
        ) as fintech_cost_reconciliation_usd_calc,
        case
            when
                is_currency_consistent = true
                then fintech_cost_reconciliation_lc_calc
            else fintech_cost_reconciliation_usd_calc
        end as fintech_cost_reconciliation,
        case
            when is_currency_consistent = true then fintech_cost_reconciliation_lc_calc * tms_fx_rate
            else fintech_cost_reconciliation_usd_calc
        end as fintech_cost_reconciliation_usd,
        credit_note_amount_diff_lc,
        credit_note_amount_diff_usd,

        -- Booleans
        is_paired_tms_transaction,
        is_paired_client_balance,
        is_paired,
        is_currency_consistent,
        abs(fintech_cost_reconciliation_usd) < 1 as is_amount_consistent,
        abs(credit_note_amount_diff_lc) < 1 as is_credit_note_amount_lc_consistent,
        has_incoming_transaction,
        is_possible_double_refund,
        row_number() over (partition by invoice_id order by paid_at desc) = 1 as unique_invoice_filter, /* filter unique invoice_ids. Duplications may happen due process issues (less than 1% of invoices) */
        -- Dates
        issued_at,
        paid_at,

        -- Timestamps
        _fivetran_synced
        -- Semi-structured data
    from base_invoices_refunds_joined
)

select
    -- IDs
    payin_refund_id,
    invoice_id,
    invoice_oid,
    client_profile_id,
    organization_id,
    financial_account_id,
    financial_transaction_id,
    netsuite_journal_entry_id,
    reconciliation_id,
    withdrawal_id,
    transaction_id,
    -- Strings
    deel_platform_type,
    payment_method,
    status,
    type,
    name,
    provider,
    currency,
    payment_currency,
    tms_currency,
    account_currency,
    transaction_type,
    refund_source,
    client_balance_currency,
    -- Numerics
    tms_fx_rate,
    settlement_amount,
    settlement_amount_usd,
    amount,
    amount_usd,
    payment_amount,
    payment_amount_usd,
    fee,
    fee_usd,
    fx_payin_spread,
    fx_payin_spread_usd,
    fintech_revenue,
    fintech_revenue_usd,
    fintech_revenue_reconciliation,
    fintech_revenue_reconciliation_usd,
    deposit_refund_from_client_balance,
    deposit_refund_from_client_balance_usd,
    refund_from_client_balance,
    refund_from_client_balance_usd,
    adjustment_from_client_balance,
    adjustment_from_client_balance_usd,
    net_payment_amount,
    net_payment_amount_usd,
    total_fees,
    total_fees_usd,
    tms_cashin,
    tms_cashin_usd,
    tms_cashout,
    tms_cashout_usd,
    net_tms_cashout,
    net_tms_cashout_usd,
    fintech_margin,
    fintech_margin_usd,
    fx_impact_payment_diff_currency_2prc_lc,
    fx_impact_payment_diff_currency_2prc_usd,
    fintech_cost_reconciliation,
    fintech_cost_reconciliation_usd,
    credit_note_amount_diff_lc,
    credit_note_amount_diff_usd,

    -- Booleans
    is_paired_tms_transaction,
    is_paired_client_balance,
    is_paired,
    is_currency_consistent,
    is_amount_consistent,
    is_credit_note_amount_lc_consistent,
    has_incoming_transaction,
    is_possible_double_refund,
    unique_invoice_filter,
    -- Dates
    issued_at,
    paid_at,

    -- Timestamps
    _fivetran_synced
    -- Semi-structured data
from final

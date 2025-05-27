-- int_fintech_parent_invoices

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with int_payment_statements as (/* platform invoices */
    select
        *,
        profile_id as client_profile_id
    from {{ ref('int_payment_statements') }}
    where
        type not in ('CREDIT_NOTE')
        and status in ('paid', 'processing')
),

base_child_invoices as (
    select
        *,
        case
            when contract_id in ('-217')
                then substring(description, position('from Payment', description) + 14, position('from Payment', description) + 21)
        end as outstanding_balance_payment_id
    from {{ ref('int_child_invoices') }}
),

int_reconciliation_invoices as (/* Link between TMS Financial transactions and invoices */
    select *
    from {{ ref('int_reconciliation_invoices') }}
    where
        is_processed = true
        /* finance analytics won't be able to fix old cases and it's impacting AR accounting dashboard; https://letsdeel.slack.com/archives/C07C8GBLCSG/p1746525594234909?thread_ts=1745859913.023199&cid=C07C8GBLCSG */
        or (is_processed = false and transaction_created_at < '2024-01-01')

),

int_treasury_account as (/* TMS financial accounts */
    select *
    from {{ ref('int_treasury_account') }}
),

int_invoice_payments_allocation as (/* Allocation of transaction amount to invoices (many-many, one-many, one-one) */
    select
        invoice_id,
        financial_transaction_id,
        iff(is_duplicated_ipt or is_financial_transaction_duplicated, 0, 1) as issues_boolean,
        /* For duplicate invoices or financial transactions, IPA allocation will be used, and the result will show as underpaid or unpaid */
        iff(direction = 'INCOMING', allocated_amount, allocated_amount * -1) * issues_boolean as allocated_amount,
        iff(direction = 'INCOMING', allocated_amount_usd, allocated_amount_usd * -1) * issues_boolean as allocated_amount_usd,
        tms_fee,
        financial_account_id,
        financial_account_currency,
        direction
    from {{ ref('int_invoice_payments_allocation') }}
),

aggregated_payin_revenue as (/* Aggregated revenue per parent invoice */
    select
        coalesce(bi.parent_invoice_id, fr.invoice_id) as parent_invoice_id,
        sum(iff(fr.revenue_stream_id = 16, fr.revenue_in_local_currency, 0)) as fx_payin_spread,
        sum(iff(fr.revenue_stream_id = 16, fr.revenue_in_usd, 0)) as fx_payin_spread_usd,
        sum(iff(fr.revenue_stream_id = 18, fr.revenue_in_local_currency, 0)) as payin_provider_fixed_revenue,
        sum(iff(fr.revenue_stream_id = 18, fr.revenue_in_usd, 0)) as payin_provider_fixed_revenue_usd,
        sum(iff(fr.revenue_stream_id = 19, fr.revenue_in_local_currency, 0)) as provider_variable_revenue,
        sum(iff(fr.revenue_stream_id = 19, fr.revenue_in_usd, 0)) as provider_variable_revenue_usd,
        sum(iff(fr.revenue_stream_id = 20, fr.revenue_in_local_currency, 0)) as payment_fees_revenue,
        sum(iff(fr.revenue_stream_id = 20, fr.revenue_in_usd, 0)) as payment_fees_revenue_usd,
        sum(iff(fr.revenue_stream_id = 76, fr.revenue_in_local_currency, 0)) as late_payment_fee_revenue,
        sum(iff(fr.revenue_stream_id = 76, fr.revenue_in_usd, 0)) as late_payment_fee_revenue_usd,
        sum(iff(fr.revenue_stream_id = 112, fr.revenue_in_local_currency, 0)) as netx_service_fee_revenue,
        sum(iff(fr.revenue_stream_id = 112, fr.revenue_in_usd, 0)) as netx_service_fee_revenue_usd,
        sum(iff(fr.revenue_stream_id = 29, fr.revenue_in_local_currency, 0)) as service_fees_revenue,
        sum(iff(fr.revenue_stream_id = 29, fr.revenue_in_usd, 0)) as service_fees_revenue_usd,
        sum(iff(fr.revenue_category = 'Fintech invoice' and fr.revenue_stream_id not in ('76', '112'), fr.revenue_in_local_currency, 0))
            as fintech_revenue,
        sum(iff(fr.revenue_category = 'Fintech invoice' and fr.revenue_stream_id not in ('76', '112'), fr.revenue_in_usd, 0)) as fintech_revenue_usd
    from {{ ref('fact_revenues_base') }} as fr
        left join base_child_invoices as bi
            on fr.invoice_id = bi.invoice_id
    where fr.revenue_category = 'Fintech invoice' or fr.revenue_stream_id in (5, 29)
    group by 1
),

outstanding_balance as (/* Outstanding invoice payments */
    select
        invoice_id,
        parent_invoice_id,
        try_cast(outstanding_balance_payment_id as number) as outstanding_balance_invoice_id,
        payment_amount,
        payment_amount_usd,
        amount as invoice_outstanding_balance_payment,
        amount_usd as invoice_outstanding_balance_payment_usd,
        amount_usd / nullif(amount, 0) as fx_outstanding_balance_invoice
    from base_child_invoices
    where
        outstanding_balance_payment_id is not null
        and status in ('paid', 'processing', 'pending')
        and type = 'PAYMENT'
),

base_outstanding_balance as (/* Calculate the % of outstanding balances to each invoice */
    select
        ir.invoice_id,
        sum(ir.invoice_payment_amount) over (partition by ir.financial_transaction_id) as total_invoice_payment_amount,
        coalesce(ob.outstanding_balance_invoice_id is not null, false) as has_outstanding_invoice,
        coalesce(ipa.invoice_id is not null, false) as has_ipa_invoice,

        /* There are 2 different flows to allocate outstanding balances
        (i) if it has InvoicePaymentAllocation, then it will go 100% to the outstanding_balance_invoice_id
        (ii) if it's a InvoicePaymentTransaction, then the calculated ratio will be the % of the invoice_payment_amount */

        case
            when has_outstanding_invoice = true and has_ipa_invoice = true then 1
            when has_outstanding_invoice = false and has_ipa_invoice = true then 0
            else ir.invoice_payment_amount / nullif(total_invoice_payment_amount, 0)
        end as ratio,

        /* For outstanding_balance_payment_usd from invoices with InvoicePaymentTransaction financial_transaction,
        it is necessary to proportionally distribute the amount to all the invoices that are linked through
        InvoicePaymentTransaction for the calculation of fintech_cost_reconciliation */
        sum(ob.invoice_outstanding_balance_payment) over (partition by ir.financial_transaction_id) as sum_outstanding_balance_payment,
        sum_outstanding_balance_payment * ratio as outstanding_balance_payment_fixed,
        case
            when pa.amount is not null
                then pa.amount
            when
                ir.deel_platform_type = 'InvoicePaymentTransaction' and ir.reconciliation_approach = 'tms_only'
                then outstanding_balance_payment_fixed
            else ob.invoice_outstanding_balance_payment
        end as outstanding_balance_payment,
        max(ob.fx_outstanding_balance_invoice) over (partition by ir.financial_transaction_id) as max_fx_outstanding_balance_invoice,
        outstanding_balance_payment * max_fx_outstanding_balance_invoice as outstanding_balance_payment_usd

    from int_reconciliation_invoices as ir
        left join outstanding_balance as ob
            on ir.invoice_id = ob.outstanding_balance_invoice_id
        left join int_invoice_payments_allocation as ipa
            on ir.invoice_id = ipa.invoice_id
        left join {{ ref('stg_deel_public__payment_adjustment') }} as pa
            on ir.invoice_id = pa.originating_invoice_id
    where
        ir.direction = 'INCOMING'
    qualify
        /* as an invoice may have many financial_transactions, the window function will remove duplications */
        row_number() over (partition by ir.invoice_id order by ir.reconciled_at desc) = 1
        and outstanding_balance_payment is not null
),

base_client_balance_transactions as (/* Invoice payments from client balance */
    select
        adjusted_item_id as invoice_id,
        sum(iff(adjusted_type = 'PAYMENT', amount_usd, 0)) as payment_from_client_balance_usd_,
        sum(iff(adjusted_type = 'OVERPAYMENT', amount_usd, 0)) as overpayment_from_client_balance_usd_,
        sum(iff(adjusted_type = 'EOR_FUNDING_PAY_OUT', amount_usd, 0)) as eor_funding_from_client_balance_usd_,
        sum(iff(adjusted_type = 'PAYMENT', amount, 0)) as payment_from_client_balance_,
        sum(iff(adjusted_type = 'OVERPAYMENT', amount, 0)) as overpayment_from_client_balance_,
        sum(iff(adjusted_type = 'EOR_FUNDING_PAY_OUT', amount, 0)) as eor_funding_from_client_balance_

    from {{ ref('int_client_balance_transactions') }}
    where
        adjusted_type in ('OVERPAYMENT', 'PAYMENT', 'EOR_FUNDING_PAY_OUT')
        and cancelled_at is null
    group by all
),

paygroup_organization as (/* PYG organizations */
    select distinct organization_id
    from {{ ref('product_admin_tags') }}
    where tag_name in ('pay group customer', 'pb - pyg migration', 'phq - pyg migration')
),

child_invoice_total_amount as (/* Calculate the sum of child invoice amount */
    select
        adjusted_parent_invoice_id as invoice_id,
        sum(amount) + coalesce(sum(iff(type in ('SHIELD_PERCENTAGE_MANAGEMENT_FEE'), 0, deel_shield_fee_lc)), 0) as sum_child_invoice_amount,
        sum(amount_usd) + coalesce(sum(iff(type in ('SHIELD_PERCENTAGE_MANAGEMENT_FEE'), 0, deel_shield_fee_usd)), 0) as sum_child_invoice_amount_usd
    from
        {{ ref('int_fintech_child_invoices') }}
    where
        /*PAYMENT_PROCESSING_FEE: duplicate revenues in the child invoice
            DEEL_PERCENTAGE_FEE: not part of the parent invoice payment amount
        */
        type not in ('PAYMENT_PROCESSING_FEE', 'DEEL_PERCENTAGE_FEE')
    group by 1
),

int_payment_statements_joined as (/* Joined base invoices */
    select
        i.invoice_id,
        i.invoice_oid,
        i.client_profile_id,
        i.organization_id,
        i.payment_method,
        i.status,
        i.type,
        i.currency,
        i.payment_currency,
        i.amount,
        i.amount_usd,
        i.payment_amount,
        i.payment_amount_usd,
        i.issued_at,
        i.paid_at,
        i.money_received_at,
        i.is_parent_invoice,
        i.shield_msa_invoice_id,
        i.adjustment as adjustment_vat,
        i.adjustment * div0(i.payment_amount_usd, i.payment_amount) as adjustment_vat_usd,
        i.payment_amount_usd / nullif(i.payment_amount, 0) as invoice_fx_rate,
        i.deel_fee,
        i.deel_fee * invoice_fx_rate as deel_fee_usd,
        i.fee_credit_applied,
        i.fee_credit_applied * invoice_fx_rate as fee_credit_applied_usd,
        abs(coalesce(bc.payment_from_client_balance_usd_, 0)) as payment_from_client_balance_usd,
        abs(coalesce(bc.payment_from_client_balance_, 0)) as payment_from_client_balance,
        abs(coalesce(bc.overpayment_from_client_balance_usd_, 0)) * -1 as overpayment_from_client_balance_usd,
        abs(coalesce(bc.overpayment_from_client_balance_, 0)) * -1 as overpayment_from_client_balance,
        abs(coalesce(bc.eor_funding_from_client_balance_usd_, 0)) as eor_funding_from_client_balance_usd,
        abs(coalesce(bc.eor_funding_from_client_balance_, 0)) as eor_funding_from_client_balance,
        i.payment_amount
        - (i.fee_credit_applied + payment_from_client_balance + overpayment_from_client_balance + eor_funding_from_client_balance)
            as net_payment_amount,
        i.payment_amount_usd
        - (fee_credit_applied_usd + payment_from_client_balance_usd + overpayment_from_client_balance_usd + eor_funding_from_client_balance_usd)
            as net_payment_amount_usd,
        ob.outstanding_balance_payment,
        ob.outstanding_balance_payment_usd,
        case
            when i.organization_id in (5230, 72564, 3536) then 'deel_internal'
            when pg.organization_id is not null then 'pay_group'
            else 'deel_external'
        end as deel_organization_type,
        ci.sum_child_invoice_amount_usd,
        i._fivetran_synced

    from int_payment_statements as i
        left join base_client_balance_transactions as bc
            on i.invoice_id = bc.invoice_id
        left join base_outstanding_balance as ob
            on i.invoice_id = ob.invoice_id
        left join paygroup_organization as pg
            on i.organization_id = pg.organization_id
        left join child_invoice_total_amount as ci
            on i.invoice_id = ci.invoice_id
),

fx_shield_revenue_usd as (
    select
        fi.parent_invoice_id as internal_msa_parent_invoice_id,
        date_trunc(month, i.paid_at) as shield_invoice_paid_at,
        sum(revenue.fintech_revenue_usd) as fintech_fx_shield_revenue_usd

    from int_payment_statements_joined as i
        left join aggregated_payin_revenue as revenue
            on i.invoice_id = revenue.parent_invoice_id
        left join base_child_invoices as fi
            on i.shield_msa_invoice_id = fi.invoice_id
    where
        i.payment_method in ('internal')
        and revenue.fintech_revenue is not null
    group by all
),

tms_reconciliations_invoices as (
    /* Treasury incoming, outgoing and net amount
    There are 3 different possible calculations
    (1) [invoice or InvoicePaymentTransaction] Normal transactions
    (2) [invoice or InvoicePaymentTransaction] Many currencies payment the same invoice. Everything will be calculated in USD
    (3) [InvoicePaymentsAllocation] new method created in 2024, that will allocate how much of the payment transaction paid each invoice
        This method is more reliable, so it will be prioritized */
    select
        'tms_only' as reconciliation_approach,
        rec_inv.deel_platform_id,
        rec_inv.invoice_id,
        rec_inv.deel_platform_type,
        sum(rec_inv.transaction_amount) as net_tms_cashin,
        sum(rec_inv.transaction_usd_amount) as net_tms_cashin_usd,
        sum(iff(rec_inv.direction = 'INCOMING', rec_inv.transaction_amount, 0)) as tms_cashin,
        sum(iff(rec_inv.direction = 'INCOMING', rec_inv.transaction_usd_amount, 0)) as tms_cashin_usd,
        sum(iff(rec_inv.direction = 'OUTGOING', rec_inv.transaction_amount, 0)) as tms_cashout,
        sum(iff(rec_inv.direction = 'OUTGOING', rec_inv.transaction_usd_amount, 0)) as tms_cashout_usd,
        sum(rec_inv.transactions_fees) as tms_fees,
        sum(rec_inv.invoice_payment_amount) as invoice_payment_amount,
        count(distinct rec_inv.financial_account_id) as count_financial_accounts,
        sum(iff(rec_inv.direction = 'OUTGOING', 1, 0)) > 0 as has_outgoing_tms_transaction,
        count(distinct rec_inv.transaction_currency) as count_currency

    from int_reconciliation_invoices as rec_inv
        left join int_treasury_account as treasury_account
            on rec_inv.financial_account_id = treasury_account.financial_account_id
        left join int_payment_statements_joined as i
            on rec_inv.invoice_id = i.invoice_id
        left join int_invoice_payments_allocation as ipa
            on rec_inv.invoice_id = ipa.invoice_id
    where ipa.invoice_id is null
    group by all
    having count_currency = 1

    union all

    /* there are cases where one invoice is paid with many transactions with different accounts with different currencies.
    For cases with different currencies, we'll convert the transaction_amount (local currency) to USD */
    select
        'tms_only' as reconciliation_approach,
        rec_inv.deel_platform_id,
        rec_inv.invoice_id,
        rec_inv.deel_platform_type,
        sum(rec_inv.transaction_amount) as net_tms_cashin,
        sum(rec_inv.transaction_usd_amount) as net_tms_cashin_usd,
        sum(iff(rec_inv.direction = 'INCOMING', rec_inv.transaction_usd_amount, 0)) as tms_cashin,
        sum(iff(rec_inv.direction = 'INCOMING', rec_inv.transaction_usd_amount, 0)) as tms_cashin_usd,
        sum(iff(rec_inv.direction = 'OUTGOING', rec_inv.transaction_usd_amount, 0)) as tms_cashout,
        sum(iff(rec_inv.direction = 'OUTGOING', rec_inv.transaction_usd_amount, 0)) as tms_cashout_usd,
        sum(rec_inv.transactions_fees_usd) as tms_fees,
        sum(iff(rec_inv.direction = 'INCOMING', rec_inv.invoice_payment_amount_usd, 0)) as invoice_payment_amount,
        count(distinct rec_inv.financial_account_id) as count_financial_accounts,
        sum(iff(rec_inv.direction = 'OUTGOING', 1, 0)) > 0 as has_outgoing_tms_transaction,
        count(distinct rec_inv.transaction_currency) as count_currency

    from int_reconciliation_invoices as rec_inv
        left join int_treasury_account as treasury_account
            on rec_inv.financial_account_id = treasury_account.financial_account_id
        left join int_payment_statements_joined as i
            on rec_inv.invoice_id = i.invoice_id
        left join int_invoice_payments_allocation as ipa
            on rec_inv.invoice_id = ipa.invoice_id
    where ipa.invoice_id is null
    group by all
    having count_currency > 1

    union all

    select
        'platform_allocation' as reconciliation_approach,
        null as deel_platform_id,
        invoice_id,
        'InvoicePaymentsAllocation' as deel_platform_type,
        sum(allocated_amount) as net_tms_cashin,
        sum(allocated_amount_usd) as net_tms_cashin_usd,
        sum(iff(direction = 'INCOMING', allocated_amount, 0)) as tms_cashin,
        sum(iff(direction = 'INCOMING', allocated_amount_usd, 0)) as tms_cashin_usd,
        sum(iff(direction = 'OUTGOING', allocated_amount, 0)) as tms_cashout,
        sum(iff(direction = 'OUTGOING', allocated_amount_usd, 0)) as tms_cashout_usd,
        sum(tms_fee) as tms_fees,
        null as invoice_payment_amount,
        count(distinct financial_account_id) as count_financial_accounts,
        sum(iff(direction = 'OUTGOING', 1, 0)) > 0 as has_outgoing_tms_transaction,
        count(distinct financial_account_currency) as count_currency
    from int_invoice_payments_allocation
    group by all
),

financial_transaction_relationship as (
    select
        financial_transaction_id,
        count(distinct invoice_id) as count_invoices
    from int_reconciliation_invoices
    group by all
),

invoice_relationship as (
    select
        invoice_id,
        count(distinct financial_transaction_id) as count_financial_transactions
    from int_reconciliation_invoices
    group by all
),

invoice_financial_transaction_relationship as (
    /*
        This defines the client_payment_invoice_type with a many-to-many relationship:
        many invoices many transactions might be 2 different cases:
           - direct multiple invoices being paid by multiple transactions.
           - l4_financial_transaction_count &  l4_invoice_count are used when
             an invoice has a single payment, but this payment is part of a many-to-many relationship
             (Example: invoice_id = 16770735, financial_transaction_id = 260386833)
    */
    select
        r1.invoice_id,
        r1.financial_transaction_id,
        count(distinct r3.financial_transaction_id) as l4_financial_transaction_count,
        count(distinct r4.invoice_id) as l4_invoice_count

    from int_reconciliation_invoices as r1
        left join int_reconciliation_invoices as r2
            on r1.financial_transaction_id = r2.financial_transaction_id
        left join int_reconciliation_invoices as r3
            on r2.invoice_id = r3.invoice_id
        left join int_reconciliation_invoices as r4
            on r3.financial_transaction_id = r4.financial_transaction_id
    group by all
),

reconciliation_invoices_agg as (
    select
        invoice_id,
        count(distinct reconciliation_id) as total_reconciliations,
        count(distinct financial_transaction_id) as total_financial_transactions,
        count(distinct reconciliation_id) > 1 as has_invoice_more_than_1_reconciliation,
        count(distinct deel_platform_type) as count_deel_platform_type,
        array_agg(reconciliation_id) within group (order by direction asc, reconciled_at desc)[0]::string as reconciliation_id,
        array_agg(netsuite_journal_entry_id) within group (order by direction asc, reconciled_at desc)[0]::string as netsuite_journal_entry_id,
        array_agg(financial_transaction_id) within group (order by direction asc, reconciled_at desc)[0]::string as financial_transaction_id,
        array_agg(transaction_created_at) within group (order by direction asc, transaction_created_at desc)[0]::string as transaction_created_at,
        array_agg(reconciled_at) within group (order by direction asc, reconciled_at desc)[0]::string as reconciled_at,
        array_agg(provider) within group (order by direction asc, reconciled_at desc)[0]::string as provider,
        array_agg(financial_account_id) within group (order by direction asc, reconciled_at desc)[0]::string
            as financial_account_id

    from int_reconciliation_invoices
    where invoice_id is not null
    group by 1
),

tms_base_table as (
    select
        tmt.invoice_id,
        ria.financial_account_id,
        tmt.invoice_payment_amount,
        tmt.deel_platform_type,
        tmt.count_currency,
        fr.count_invoices,
        tmt.reconciliation_approach,
        ria.provider,
        tmt.count_financial_accounts,
        tmt.has_outgoing_tms_transaction,
        tmt.tms_cashin,
        tmt.tms_cashin_usd,
        tmt.tms_cashout,
        tmt.tms_cashout_usd,
        if.l4_financial_transaction_count,
        if.l4_invoice_count,
        if.l4_financial_transaction_count > 1 and if.l4_invoice_count > 1 as is_many_to_many,
        i.net_payment_amount,
        i.net_payment_amount_usd,
        sum(i.net_payment_amount) over (partition by tmt.deel_platform_id, tmt.deel_platform_type) as total_invoice_payment_amount,
        iff(tmt.deel_platform_type = 'InvoicePaymentTransaction', i.net_payment_amount / nullif(total_invoice_payment_amount, 0), 1)
            as transaction_ratio,
        /* for reconciliations deel_platform_type = 'InvoicePaymentTransaction' it's possible for a transaction to have more than 1 invoice.
        for these cases, it's necesssary to apply a normalization to calculate the proportion that was paid for each invoice */
        tmt.tms_fees * transaction_ratio as tms_fees,
        tmt.net_tms_cashin * transaction_ratio as net_tms_cashin,
        tmt.net_tms_cashin_usd * transaction_ratio as net_tms_cashin_usd,
        ria.total_reconciliations,
        ria.total_financial_transactions,
        ria.reconciliation_id,
        ria.netsuite_journal_entry_id,
        ria.financial_transaction_id,
        ria.has_invoice_more_than_1_reconciliation,
        ria.transaction_created_at,
        ria.reconciled_at,
        a.currency_code,
        a.name

    from tms_reconciliations_invoices as tmt
        left join reconciliation_invoices_agg as ria
            on tmt.invoice_id = ria.invoice_id
        left join int_payment_statements_joined as i
            on tmt.invoice_id = i.invoice_id
        left join int_treasury_account as a
            on ria.financial_account_id = a.financial_account_id
        left join financial_transaction_relationship as fr
            on ria.financial_transaction_id = fr.financial_transaction_id
        left join invoice_financial_transaction_relationship as if
            on
                tmt.invoice_id = if.invoice_id
                and ria.financial_transaction_id = if.financial_transaction_id
    where
        tmt.invoice_id is not null
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['i.invoice_id', 'i.organization_id','t.financial_account_id',
                                    't.reconciliation_id', 't.deel_platform_type', 'net_tms_cashin']) }} as payin_id,
        i.invoice_id,
        i.invoice_oid,
        i.client_profile_id,
        i.organization_id,
        t.financial_account_id,
        t.financial_transaction_id,
        t.netsuite_journal_entry_id,
        t.reconciliation_id,
        -- Strings
        i.payment_method,
        i.status,
        i.type,
        i.currency,
        i.payment_currency,
        t.name,
        t.provider,
        iff(t.count_currency > 1, 'USD', t.currency_code) as account_currency,
        case
            when i.payment_method in ('client_balance', 'fee_credits') then i.payment_method
            else t.reconciliation_approach
        end as reconciliation_approach,
        t.deel_platform_type,
        case
            when t.is_many_to_many and t.count_financial_accounts = 1 and t.count_currency = 1 then 'many invoices many transaction'
            when
                t.is_many_to_many and t.count_financial_accounts > 1 and t.count_currency = 1
                then 'many invoices many transactions - same currency multiple accounts'
            when
                t.is_many_to_many and t.count_financial_accounts > 1 and t.count_currency = 1
                then 'many invoices many transaction - multiple currencies'
            when
                t.count_invoices = 1 and t.total_financial_transactions = 1 and t.count_financial_accounts = 1 and t.count_currency = 1
                then 'one invoice one transaction'
            when
                t.count_invoices = 1 and t.total_financial_transactions > 1 and t.count_financial_accounts = 1 and t.count_currency = 1
                then 'one invoice many transactions - same account'
            when
                t.count_invoices = 1 and t.total_financial_transactions > 1 and t.count_financial_accounts > 1 and t.count_currency = 1
                then 'one invoice many transactions - same currency multiple accounts'
            when
                t.count_invoices = 1 and t.total_financial_transactions > 1 and t.count_financial_accounts > 1 and t.count_currency > 1
                then 'one invoice many transactions - multiple currencies'
            when
                t.count_invoices > 1 and t.total_financial_transactions = 1 and t.count_financial_accounts = 1 and t.count_currency = 1
                then 'many invoices one transaction'
            when t.financial_account_id is null then 'not paired tms transaction'
        end as client_payment_invoice_type,
        i.deel_organization_type,
        -- Numerics
        coalesce(
            t.net_tms_cashin_usd / nullif(t.net_tms_cashin, 0),
            i.payment_amount_usd / nullif(i.payment_amount, 0)
        ) as tms_fx_rate,
        i.amount,
        i.amount_usd,
        i.payment_amount,
        i.payment_amount_usd,
        i.deel_fee,
        i.deel_fee_usd,
        i.adjustment_vat,
        i.adjustment_vat_usd,
        i.sum_child_invoice_amount_usd,
        r.fx_payin_spread,
        round(r.fx_payin_spread_usd, 2) as fx_payin_spread_usd,
        r.payin_provider_fixed_revenue,
        round(r.payin_provider_fixed_revenue_usd, 2) as payin_provider_fixed_revenue_usd,
        r.provider_variable_revenue,
        r.provider_variable_revenue_usd,
        r.payment_fees_revenue,
        r.payment_fees_revenue_usd,
        r.late_payment_fee_revenue,
        r.late_payment_fee_revenue_usd,
        r.netx_service_fee_revenue,
        r.netx_service_fee_revenue_usd,
        r.fintech_revenue,
        r.fintech_revenue_usd,
        coalesce(sr.fintech_fx_shield_revenue_usd, 0) as fintech_fx_shield_revenue_usd,
        r.service_fees_revenue,
        r.service_fees_revenue_usd,
        round(
            (
                i.payment_amount
                - i.amount
                - i.deel_fee
                - coalesce(i.adjustment_vat, 0)
                - coalesce(r.fintech_revenue, 0)
            ),
            2
        )
            as fintech_revenue_reconciliation,
        round(
            (
                i.payment_amount_usd
                - i.amount_usd
                - i.deel_fee_usd
                - coalesce(i.adjustment_vat_usd, 0)
                - coalesce(r.fintech_revenue_usd, 0)
            ),
            2
        )
            as fintech_revenue_reconciliation_usd,
        i.payment_from_client_balance_usd,
        i.payment_from_client_balance,
        i.overpayment_from_client_balance_usd,
        i.overpayment_from_client_balance,
        i.eor_funding_from_client_balance_usd,
        i.eor_funding_from_client_balance,
        i.fee_credit_applied,
        i.fee_credit_applied_usd,
        i.net_payment_amount,
        i.net_payment_amount_usd,
        t.tms_fees,
        t.tms_fees * tms_fx_rate as tms_fees_usd,
        t.net_tms_cashin,
        t.net_tms_cashin_usd,
        t.tms_cashin,
        t.tms_cashin_usd,
        t.tms_cashout,
        t.tms_cashout_usd,
        i.outstanding_balance_payment,
        i.outstanding_balance_payment_usd,
        (coalesce(r.fintech_revenue, 0) - coalesce(t.tms_fees, 0)) as fintech_margin,
        (coalesce(r.fintech_revenue_usd, 0) - (coalesce(t.tms_fees, 0) * tms_fx_rate)) as fintech_margin_usd,
        case
            when
                (
                    t.count_currency > 1
                    or iff(t.currency_code = i.payment_currency, true, false) = false
                )
                and t.currency_code is not null /* iff is not paired, calculate the cost reconciliation in LC */
                then
                    round(
                        coalesce(i.net_payment_amount_usd, 0)
                        - coalesce(t.net_tms_cashin_usd, 0)
                        - coalesce(tms_fees_usd, 0)
                        - coalesce(i.outstanding_balance_payment_usd, 0),
                        2
                    )
            else
                round(
                    coalesce(i.net_payment_amount, 0)
                    - coalesce(t.net_tms_cashin, 0)
                    - coalesce(t.tms_fees, 0)
                    - coalesce(i.outstanding_balance_payment, 0),
                    2
                )
        end as fintech_cost_reconciliation,
        round(fintech_cost_reconciliation * tms_fx_rate, 2) as fintech_cost_reconciliation_usd,
        /* parent invoice amount - parent invoice FX shield revenue - child invoice amount (with the shield revenue) */
        round(
            i.payment_amount_usd
            - coalesce(r.fintech_revenue_usd, 0)
            - coalesce(sr.fintech_fx_shield_revenue_usd, 0)
            - coalesce(i.deel_fee_usd, 0)
            - coalesce(i.adjustment_vat_usd, 0)
            - coalesce(i.sum_child_invoice_amount_usd, 0), 2
        ) as parent_child_amount_diff,
        -- Booleans
        i.is_parent_invoice,
        t.has_invoice_more_than_1_reconciliation,
        t.has_outgoing_tms_transaction,
        iff(t.financial_account_id is not null, true, false) as is_paired_tms_transaction,
        iff(t.currency_code = i.payment_currency, true, false) as is_currency_consistent,
        abs(parent_child_amount_diff) < 1
        or div0(abs(parent_child_amount_diff), i.sum_child_invoice_amount_usd) <= 0.0005 as is_parent_child_amount_consistent,
        row_number() over (partition by i.invoice_id order by i.paid_at desc) = 1 as unique_invoice_filter, /* filter unique invoice_ids. Duplications may happen due process issues (less than 1% of invoices) */
        -- Timestamps
        i.issued_at,
        i.paid_at,
        sr.shield_invoice_paid_at,
        t.transaction_created_at,
        t.reconciled_at,
        i.money_received_at,
        i._fivetran_synced

    from
        int_payment_statements_joined as i
        left join aggregated_payin_revenue as r
            on i.invoice_id = r.parent_invoice_id
        left join tms_base_table as t
            on i.invoice_id = t.invoice_id
        left join fx_shield_revenue_usd as sr
            on i.invoice_id = sr.internal_msa_parent_invoice_id

    where
        i.payment_method not in ('internal')
)

select
    -- IDs
    payin_id,
    invoice_id,
    invoice_oid,
    client_profile_id,
    organization_id,
    financial_account_id,
    financial_transaction_id,
    netsuite_journal_entry_id,
    reconciliation_id,
    -- Strings
    payment_method,
    status,
    type,
    currency,
    payment_currency,
    provider,
    name,
    account_currency,
    reconciliation_approach,
    client_payment_invoice_type,
    case
        when is_paired_tms_transaction = false and coalesce(net_payment_amount, 0) > 0 and coalesce(payment_from_client_balance, 0) = 0 then 'unpaid'
        when abs(fintech_cost_reconciliation_usd) <= 2 then 'fully paid'
        when fintech_cost_reconciliation_usd >= 50 then 'major underpaid'
        when fintech_cost_reconciliation_usd > 2 then 'underpaid'
        when fintech_cost_reconciliation_usd < -2 then 'overpaid'
    end as fintech_invoice_payment_status,
    case
        when
            is_paired_tms_transaction = false and coalesce(net_payment_amount, 0) > 0 and coalesce(payment_from_client_balance, 0) = 0
            then '1. unpaid'
        when abs(fintech_cost_reconciliation_usd) <= 2 then '2. fully paid'
        when fintech_cost_reconciliation_usd >= 4.9 and fintech_cost_reconciliation_usd <= 5.1 then '3.1.1 underpaid_5_usd'
        when fintech_cost_reconciliation_usd >= 9.9 and fintech_cost_reconciliation_usd <= 10.1 then '3.1.2 underpaid_10_usd'
        when fintech_cost_reconciliation_usd >= 20.9 and fintech_cost_reconciliation_usd <= 20.1 then '3.1.3 underpaid_20_usd'
        when fintech_cost_reconciliation_usd >= 24.9 and fintech_cost_reconciliation_usd <= 25.1 then '3.1.4 underpaid_25_usd'
        when fintech_cost_reconciliation_usd >= 29.9 and fintech_cost_reconciliation_usd <= 30.1 then '3.1.5 underpaid_30_usd'
        when fintech_cost_reconciliation_usd >= 1000 then '3.4 underpaid_1000_above'
        when fintech_cost_reconciliation_usd >= 100 then '3.3 underpaid_100_1000'
        when fintech_cost_reconciliation_usd >= 50 then '3.2 underpaid_50_100'
        when fintech_cost_reconciliation_usd >= 2 then '3.1 underpaid_2_50'
        when fintech_cost_reconciliation_usd <= -2 and abs(fintech_cost_reconciliation_usd + tms_fees_usd) < 1 then '4.4 overpaid_tms_fee'
        when fintech_cost_reconciliation_usd <= -1000 then '4.3 overpaid_1000_above'
        when fintech_cost_reconciliation_usd <= -50 then '4.2 overpaid_50_1000'
        when fintech_cost_reconciliation_usd <= -2 then '4.1 overpaid_2_50'
    end as fintech_invoice_payment_sub_status,
    deel_organization_type,
    -- Numerics
    amount,
    amount_usd,
    payment_amount,
    payment_amount_usd,
    deel_fee,
    deel_fee_usd,
    adjustment_vat,
    adjustment_vat_usd,
    sum_child_invoice_amount_usd,
    fx_payin_spread,
    fx_payin_spread_usd,
    payin_provider_fixed_revenue,
    payin_provider_fixed_revenue_usd,
    provider_variable_revenue,
    provider_variable_revenue_usd,
    payment_fees_revenue,
    payment_fees_revenue_usd,
    fintech_revenue,
    fintech_revenue_usd,
    fintech_fx_shield_revenue_usd,
    service_fees_revenue,
    service_fees_revenue_usd,
    fintech_revenue_reconciliation,
    fintech_revenue_reconciliation_usd,
    payment_from_client_balance,
    payment_from_client_balance_usd,
    overpayment_from_client_balance,
    overpayment_from_client_balance_usd,
    eor_funding_from_client_balance,
    eor_funding_from_client_balance_usd,
    fee_credit_applied,
    fee_credit_applied_usd,
    net_payment_amount,
    net_payment_amount_usd,
    tms_fees,
    tms_fees_usd,
    tms_cashin,
    tms_cashin_usd,
    tms_cashout,
    tms_cashout_usd,
    net_tms_cashin,
    net_tms_cashin_usd,
    outstanding_balance_payment,
    outstanding_balance_payment_usd,
    fintech_cost_reconciliation,
    fintech_cost_reconciliation_usd,
    fintech_margin,
    fintech_margin_usd,
    parent_child_amount_diff,
    -- Booleans
    is_parent_invoice,
    has_invoice_more_than_1_reconciliation,
    has_outgoing_tms_transaction,
    is_paired_tms_transaction,
    is_currency_consistent,
    is_parent_child_amount_consistent,
    unique_invoice_filter,
    -- Timestamps
    issued_at,
    paid_at,
    shield_invoice_paid_at,
    transaction_created_at,
    reconciled_at,
    money_received_at,
    _fivetran_synced
from final
where not (payin_id in ('dcd1ebad11fa417a9960085c487f512c') and unique_invoice_filter = false) -- temp remove until the source of the duplication is identified and resolved.

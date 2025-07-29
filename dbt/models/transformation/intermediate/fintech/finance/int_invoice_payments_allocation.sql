-- int_invoice_payments_allocation

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with int_client_balance_transactions as ( /* client balance transactions, utilizing the adjusted finance fields*/
    select
        adjusted_item_id as payments_transaction_id,
        sum(amount) as allocated_to_balance
    from {{ ref('int_client_balance_transactions') }}
    where
        cancelled_at is null
        and adjusted_type in ('BALANCE_TRANSFER')
    group by all
),

automatically_reconciled as ( /* to obtain amounts that are automatically reconciled */
    select distinct
        payment_transaction_id,
        invoice_id
    from {{ ref('stg_deel_public__profile_events') }}
    where
        type = 'payments.transaction.linked'
        and actor_type is null
),

payments_transaction_allocations as (
    select *
    from {{ ref('stg_deel_client_payments__payments_transaction_allocations') }}
),

base_ipt_refunded as (/* amount from manual refunds */
    select
        payments_transaction_id,
        sum(amount * -1) as refunded_amount

    from payments_transaction_allocations
    where
        resource_type = 'MANUAL_REFUND'
    group by all
),

payments_transaction_allocations__reserved_funds as (
    select
        payments_transaction_id,
        sum(amount) as reserved_funds_for_invoice
    from payments_transaction_allocations
    where
        resource_type = 'RESERVED_FUNDS'
    group by all
),

payments_transaction_allocations__payments_statements as (/*payment statements from allocation tool*/
    select
        i.*,
        i.amount as allocated_amount,
        i.amount * div0(bi.amount_usd, bi.amount) as allocated_amount_usd,
        bi.organization_id,
        sum(i.amount) over (partition by i.payments_transaction_id) as total_allocated_to_invoices_amount
    from payments_transaction_allocations as i
        left join {{ ref('int_payment_statements') }} as bi
            on i.invoice_id = bi.invoice_id
    where
        i.resource_type = 'PAYMENT_STATEMENT'
        and i.amount is not null
),

payments_transaction_allocations__client_balance as (/*client balances from allocation tool*/
    select
        p.*,
        b.organization_id,
        b.client_balance_transaction_id,
        b.adjusted_type
    from {{ ref('stg_deel_client_payments__payments_transaction_allocations') }} as p
        left join {{ ref('int_client_balance_transactions') }} as b
            on p.invoice_id = b.client_balance_transaction_id
    where
        p.resource_type = 'CLIENT_BALANCE'
),

base_ipt as (/* payment_transaction and invoice allocated amount */
    select
        i.payments_transaction_allocations_id,
        i.payments_transaction_id,
        i.invoice_id,
        i.organization_id,
        null as client_balance_transaction_id,
        null as adjusted_type,

        i.resource_type,
        pt.allocation_status,

        coalesce(cb.allocated_to_balance, 0) as allocated_to_balance,
        coalesce(ir.refunded_amount, 0) as refunded_amount,
        i.allocated_amount,
        i.allocated_amount_usd,
        i.total_allocated_to_invoices_amount,
        rf.reserved_funds_for_invoice,

        ar.invoice_id is not null as is_automatically_reconciled,

        tr.created_at
    from payments_transaction_allocations__payments_statements as i
        left join {{ ref('base_deel_payments__payment_transactions') }} as tr
            on i.payments_transaction_id = tr.payment_transaction_id
        left join int_client_balance_transactions as cb
            on i.payments_transaction_id = cb.payments_transaction_id
        left join payments_transaction_allocations__reserved_funds as rf
            on i.payments_transaction_id = rf.payments_transaction_id
        left join base_ipt_refunded as ir
            on i.payments_transaction_id = ir.payments_transaction_id
        left join {{ ref('stg_deel_admin__payments_transaction_info') }} as pt
            on i.payments_transaction_id = pt.payments_transaction_id
        left join automatically_reconciled as ar
            on
                i.invoice_id = ar.invoice_id
                and i.payments_transaction_id = ar.payment_transaction_id

    where
        pt.allocation_status is not null
    order by i.payments_transaction_id asc
),

payments_transaction_allocations__client_balance_exclude_ps as (/*keep only client balances transactions - exclude payments_transaction_id cliente balances + ps */
    select
        pta.payments_transaction_allocations_id,
        pta.payments_transaction_id,
        null as invoice_id,
        pta.organization_id,
        pta.client_balance_transaction_id,
        pta.adjusted_type,

        pta.resource_type,
        'FULLY_ALLOCATED' as allocation_status,

        pta.amount as allocated_to_balance,
        0 as refunded_amount,
        0 as allocated_amount,
        0 as allocated_amount_usd,
        0 as total_allocated_to_invoices_amount,
        0 as reserved_funds_for_invoice,

        false as is_automatically_reconciled,

        pta.created_at
    from payments_transaction_allocations__client_balance as pta
    where
        not exists (
            select 1
            from payments_transaction_allocations__payments_statements as ps
            where ps.payments_transaction_id = pta.payments_transaction_id
        )
),

base_ipt_unioned as (/*union payment statements and client balance transactions*/
    select *
    from base_ipt

    union all

    select *
    from payments_transaction_allocations__client_balance_exclude_ps
),

base_ipt_unioned_flag as (/* classify if the payment_transaction is Invoice (1:1) or InvoicePaymentTransaction (1:many or many:many) */
    select
        payments_transaction_id,
        count(distinct invoice_id) as count_invoices,
        iff(count_invoices > 1, 'InvoicePaymentTransaction', 'Invoice') as deel_platform_type,
        iff(count_invoices > 1, 'ipt', 'for_one_invoice') as payment_transaction_type
    from base_ipt_unioned
    group by all
),

base_tms as (/* join TMS transaction & reconciliation */
    select
        t.financial_transaction_id,
        t.reconciliation_id,
        r.deel_platform_id,
        r.deel_platform_type,
        t.financial_account_id,
        r.netsuite_journal_entry_id,
        r.payments_transaction_id,
        t.payment_transaction_id as transaction_payments_transaction_id,
        t.is_grouped_reconciliation,

        t.provider,
        ta.name,
        ta.currency_code,
        t.direction,

        t.amount,
        t.usd_amount,
        t.fee,
        t.fee * div0(t.usd_amount, t.amount) as usd_fee,
        t.created_at,
        r.created_at as reconciled_at,
        coalesce(year(r.created_at) = 2024, false) or year(t.created_at) = 2024 as is_transaction_or_reconciliation_in_2024

    from
        {{ ref('int_treasury_reconciliations') }} as r
        left join {{ ref('int_treasury_transactions') }} as t
            on r.reconciliation_id = t.reconciliation_id
        left join {{ ref('int_treasury_account') }} as ta
            on t.financial_account_id = ta.financial_account_id
    where
        t.direction = 'INCOMING'
        and (
            r.is_processed = true
            /* finance analytics won't be able to fix old cases and it's impacting AR accounting dashboard; https://letsdeel.slack.com/archives/C07C8GBLCSG/p1746525594234909?thread_ts=1745859913.023199&cid=C07C8GBLCSG */
            or (r.is_processed = false and t.created_at < '2024-01-01')
        )
),

base_tms_grouped_rec_2024 as (
    select *
    from base_tms
    where
        is_grouped_reconciliation = true
        and is_transaction_or_reconciliation_in_2024
),


base_ipt_unioned_tms as (/* join IPT (InvoicePaymentTransaction) with TMS */
    select
        -- IDs
        bi.payments_transaction_allocations_id,
        bi.payments_transaction_id,
        bi.invoice_id,
        bi.organization_id,
        bi.resource_type,
        coalesce(
            bt_2024.financial_transaction_id,
            bt_p.financial_transaction_id,
            bt_ip.financial_transaction_id,
            bt_i.financial_transaction_id,
            bt_cb.financial_transaction_id
        )
            as financial_transaction_id,
        coalesce(bt_2024.reconciliation_id, bt_p.reconciliation_id, bt_ip.reconciliation_id, bt_i.reconciliation_id, bt_cb.reconciliation_id)
            as reconciliation_id,
        coalesce(bt_2024.deel_platform_id, bt_p.deel_platform_id, bt_ip.deel_platform_id, bt_i.deel_platform_id, bt_cb.deel_platform_id)
            as deel_platform_id,
        coalesce(
            bt_2024.financial_account_id, bt_p.financial_account_id, bt_ip.financial_account_id, bt_i.financial_account_id, bt_cb.financial_account_id
        )
            as financial_account_id,
        coalesce(
            bt_2024.netsuite_journal_entry_id,
            bt_p.netsuite_journal_entry_id,
            bt_ip.netsuite_journal_entry_id,
            bt_i.netsuite_journal_entry_id,
            bt_cb.netsuite_journal_entry_id
        )
            as netsuite_journal_entry_id,
        -- Strings
        case
            when bt_2024.transaction_payments_transaction_id is not null then 'grouped_reconciliation__payments_transaction_id'
            when bt_p.financial_transaction_id is not null then 'ipt'
            when bt_ip.financial_transaction_id is not null then 'invoice__payments_transaction_id'
            when bt_i.financial_transaction_id is not null then 'invoice__invoice_id'
        end as ipt_join_type,
        bif.payment_transaction_type,
        coalesce(bt_2024.deel_platform_type, bt_p.deel_platform_type, bt_ip.deel_platform_type, bt_i.deel_platform_type, bt_cb.deel_platform_type)
            as deel_platform_type,
        coalesce(bt_2024.provider, bt_p.provider, bt_ip.provider, bt_i.provider, bt_cb.provider) as tms_provider,
        coalesce(bt_2024.name, bt_p.name, bt_ip.name, bt_i.name, bt_cb.name) as financial_account_name,
        coalesce(bt_2024.currency_code, bt_p.currency_code, bt_ip.currency_code, bt_i.currency_code, bt_cb.currency_code)
            as financial_account_currency,
        coalesce(bt_2024.direction, bt_p.direction, bt_ip.direction, bt_i.direction, bt_cb.direction) as direction,
        bi.allocation_status,
        -- Numerics
        bi.allocated_to_balance,
        bi.refunded_amount,
        bi.allocated_amount,
        bi.allocated_amount_usd,
        bi.total_allocated_to_invoices_amount,
        bi.reserved_funds_for_invoice,
        coalesce(bt_2024.amount, bt_p.amount, bt_ip.amount, bt_i.amount, bt_cb.amount) as tms_amount,
        coalesce(bt_2024.fee, bt_p.fee, bt_ip.fee, bt_i.fee, bt_cb.fee) as tms_fee,
        coalesce(bt_2024.usd_amount, bt_p.usd_amount, bt_ip.usd_amount, bt_i.usd_amount, bt_cb.usd_amount) as tms_usd_amount,
        coalesce(bt_2024.usd_fee, bt_p.usd_fee, bt_ip.usd_fee, bt_i.usd_fee, bt_cb.usd_fee) as tms_usd_fee,
        -- Booleans
        bi.is_automatically_reconciled,
        -- Dates
        -- Timestamps
        bi.created_at,
        coalesce(bt_2024.created_at, bt_p.created_at, bt_ip.created_at, bt_i.created_at, bt_cb.created_at) as tms_created_at,
        coalesce(bt_2024.reconciled_at, bt_p.reconciled_at, bt_ip.reconciled_at, bt_i.reconciled_at, bt_cb.reconciled_at) as tms_reconciled_at

    -- Semi-structured data

    from base_ipt_unioned as bi
        left join base_ipt_unioned_flag as bif
            on bi.payments_transaction_id = bif.payments_transaction_id
        /* The IPT can be joined using 5 different formats:
        0. Only for 2024, where the reconciliations were grouped, use the financial_transaction.payments_transaction_id to join with the ipa payments transaction
        1.	bt_p: for a many-to-many relationship, when deel_platform_type = 'InvoicePaymentTransaction'.
        2.1. bt_ip: for a 1:1 join, using the IPT payments_transaction_id as the key.
        2.2. bt_i: for a 1:1 join, using the TMS deel_platform_id as the key.
            The bt_ip format (2.1) was introduced in 2024 and is more reliable, taking priority over the bt_i format (2.2).
            There may be some overlap between 2.1 and 2.2 for certain transactions, which is why null checks for bt_ip.payments_transaction_id were included.
        3. bt_cb: for a 1:1 join with the ClientBalanceTransaction, using the payments_transaction_id as the key.
         */
        left join base_tms_grouped_rec_2024 as bt_2024
            on bi.payments_transaction_id = bt_2024.transaction_payments_transaction_id

        left join base_tms as bt_p
            on
                bi.payments_transaction_id = bt_p.deel_platform_id
                and bt_p.deel_platform_type = 'InvoicePaymentTransaction'

                /*this join should only occur if the joins above do not return results*/
                and bt_2024.transaction_payments_transaction_id is null
        left join base_tms as bt_ip
            on
                bi.payments_transaction_id = bt_ip.payments_transaction_id
                and bt_ip.deel_platform_type in ('Invoice', 'InvoicePaymentTransaction')

                /*this join should only occur if the joins above do not return results*/
                and bt_2024.transaction_payments_transaction_id is null
                and bt_p.deel_platform_id is null
        left join base_tms as bt_i
            on
                bi.invoice_id = bt_i.deel_platform_id
                and bt_i.deel_platform_type = 'Invoice'
                and bif.deel_platform_type = bt_i.deel_platform_type

                /*this join should only occur if the joins above do not return results*/
                and bt_2024.transaction_payments_transaction_id is null
                and bt_p.transaction_payments_transaction_id is null
                and bt_ip.payments_transaction_id is null
        left join base_tms as bt_cb
            on
                bi.client_balance_transaction_id = bt_cb.deel_platform_id
                and bt_cb.deel_platform_type = 'ClientBalance'
                and bi.adjusted_type = 'BALANCE_TRANSFER'


                /*this join should only occur if the joins above do not return results*/
                and bt_2024.transaction_payments_transaction_id is null
                and bt_p.deel_platform_id is null
                and bt_ip.payments_transaction_id is null
                and bt_i.deel_platform_id is null

),

duplicated_financial_transaction as ( /*find duplicated financial transactions, this is an error in tms*/
    select
        financial_transaction_id,
        count(distinct payments_transaction_id) as count_payments_transaction_id,
        count_payments_transaction_id > 1 as is_financial_transaction_duplicated
    from base_ipt_unioned_tms
    group by all
),

with_status as ( /* calculated fields */
    select
        -- IDs
        bt.payments_transaction_allocations_id,
        bt.payments_transaction_id,
        bt.invoice_id,
        bt.organization_id,
        bt.financial_transaction_id,
        bt.reconciliation_id,
        bt.deel_platform_id,
        bt.financial_account_id,
        bt.netsuite_journal_entry_id,
        -- Strings
        bt.resource_type,
        bt.ipt_join_type,
        bt.payment_transaction_type,
        bt.deel_platform_type,
        bt.tms_provider,
        bt.financial_account_name,
        bt.financial_account_currency,
        bt.direction,
        bt.allocation_status,
        -- Numerics
        bt.allocated_to_balance,
        bt.refunded_amount,
        bt.allocated_amount,
        bt.allocated_amount_usd,
        bt.total_allocated_to_invoices_amount,
        coalesce(bt.reserved_funds_for_invoice, 0) as reserved_funds_for_invoice,
        bt.tms_amount,
        bt.tms_fee,
        bt.tms_usd_amount,
        bt.tms_usd_fee,

        bt.total_allocated_to_invoices_amount + bt.allocated_to_balance as total_allocated_amount,
        round(bt.tms_amount - total_allocated_amount + bt.refunded_amount - coalesce(bt.reserved_funds_for_invoice, 0), 2)
            as to_be_allocated_amount,
        case
            when bt.tms_amount is null then 'missing_treasury_amount'
            when to_be_allocated_amount >= -1 then 'no_issues_allocation_amount'
            else 'issues_with_allocation_amount'
        end as status,
        -- Booleans
        count(*) over (partition by bt.payments_transaction_allocations_id) > 1 as is_duplicated_ipt,

        ft.is_financial_transaction_duplicated,
        bt.is_automatically_reconciled,
        -- Dates
        -- Timestamps
        bt.created_at,
        bt.tms_created_at,
        bt.tms_reconciled_at
    from base_ipt_unioned_tms as bt
        left join duplicated_financial_transaction as ft
            on bt.financial_transaction_id = ft.financial_transaction_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'payments_transaction_allocations_id',
            'payments_transaction_id',
            'financial_transaction_id',
            'reconciliation_id']) }}
            as unique_key,
        -- IDs
        payments_transaction_allocations_id,
        payments_transaction_id,
        invoice_id,
        organization_id,
        financial_transaction_id,
        reconciliation_id,
        deel_platform_id,
        financial_account_id,
        netsuite_journal_entry_id,
        -- Strings
        resource_type,
        ipt_join_type,
        status,
        payment_transaction_type,
        deel_platform_type,
        tms_provider,
        financial_account_name,
        financial_account_currency,
        direction,
        allocation_status,
        -- Numerics
        allocated_to_balance,
        refunded_amount,
        allocated_amount,
        allocated_amount_usd,
        total_allocated_to_invoices_amount,
        reserved_funds_for_invoice,
        tms_amount,
        tms_fee,
        tms_usd_amount,
        tms_usd_fee,
        total_allocated_amount,
        to_be_allocated_amount,
        -- Booleans
        is_duplicated_ipt,
        is_financial_transaction_duplicated,
        is_automatically_reconciled,
        -- Dates
        -- Timestamps
        created_at,
        tms_created_at,
        tms_reconciled_at

        -- Semi-structured data
    from with_status
)

select * from final

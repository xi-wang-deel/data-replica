
                    with client_balance_refund as (
    select
        i.id as receiptid,
        cb.type
    from
        deel_public.client_balance_transactions as cb
    inner join deel_public.invoice as i on cb.item_id = i.id
    where
        cb.cancelled_at is NULL
        and cb.type in ('REFUND', 'DEPOSIT_REFUND')
        and i.status in ('pending', 'processing', 'paid', 'refunded')
        and coalesce(i.issued_at, i.created_at) = :daterange
        and cb.amount <> 0
        -- If amount is positive and cb type is 'REFUND', then it's a data issue
        and i.amount < 0
        and i.id > 0
),

client_balance_refund_agg as (
    select
        lower(client_balance_refund.type) as event_type,
        iff(nt.externalid is not NULL, TRUE, FALSE) as is_migrated,
        count(*)
    from
        client_balance_refund
    left join netsuite2.transaction as nt
        on
            client_balance_refund.receiptid = nt.custbodydeel_invoice_id
            and not nt._fivetran_deleted
            and not nt.isreversal
            and nt.reversaldate is NULL
            and nt.externalid like '%CLIENT_BALANCE%REFUND%'
    group by all
),
client_balance_applied_on_withdrawal as (
    select
        cb.created_at as transactiondate,
        cb.currency,
        cb.organization_id as externalentityid,
        fa.netsuiteaccountid::text,
        ft.amount,
        ft.currency,
        r.id as externalid,
        p.fees as paymentfees
    from
        deel_public.client_balance_transactions as cb
    inner join deel_public.withdrawal as w on cb.item_id = w.id
    inner join deel_treasury.reconciliations as r
        on
            w.id = r.deelplatformid
            and r.deelplatformtype = 'Withdrawal'
            and r.isreconciled
            and r.deletedat is NULL
    inner join
        deel_treasury.financial_transactions as ft
        on r.id = ft.reconciliationid
    inner join
        deel_treasury.financial_accounts as fa
        on ft.financialaccountid = fa.id
    inner join deel_public.transaction as t on w.internal_tx_id = t.id
    inner join deel_payments.payment as p
        on
            p.client_ref = t.id::text
            and p.deleted_at is NULL
    where
        cb.cancelled_at is NULL
        and cb.type = 'WITHDRAWAL'
        and cb.created_at = :daterange
),

client_balance_applied_on_withdrawal_agg as (
    select
        'client_balance_migrated_applied_on_withdrawal' as event_type,
        iff(nt.externalid is not NULL, TRUE, FALSE) as is_migrated,
        count(*)
    from
        client_balance_applied_on_withdrawal
    left join netsuite2.transaction as nt
        on
            nt.custbodytms_reconciliation_id::text = client_balance_applied_on_withdrawal.externalid::text
            and not nt._fivetran_deleted
            and not nt.isreversal
            and nt.reversaldate is NULL
            and nt.externalid like '%CLIENT_BALANCE_APPLIED_ON_WITHDRAWAL%'
    group by all
),billing_credit_prepaid as (
    select
        i.id as externalid,
        fbt.organization_id as externalentityid,
        fbt.amount,
        i.currency,
        fbt.created_at as transactiondate
    from
        deel_public.fee_balance_transactions as fbt
    inner join deel_public.invoice as i
        on fbt.invoice_id = i.id
    where
        fbt.type = 'PREPAID_BILLING_DEBIT'
        and i.status in ('paid', 'pending', 'processing')
        and fbt.amount <> 0
        and cancelled_at is NULL
        AND fbt.created_at =:daterange
),

billing_credit_prepaid_agg as (
    select
        'billing_credit_prepaid' as event_type,
        iff(nt.externalid is not NULL, TRUE, FALSE) as is_migrated,
        count(*)
    from billing_credit_prepaid
    left join netsuite2.transaction as nt
        on
            nt.externalid = ('BILLING_CREDIT_PREPAID:' || billing_credit_prepaid.externalid)
            and not nt._fivetran_deleted
            and not nt.isreversal
            and nt.reversaldate is NULL
    group by all
),billing_coupon_credited AS (
    SELECT
        i.id AS externalid,
        fbt.organization_id AS externalentityid,
        fbt.amount,
        i.currency,
        fbt.created_at AS transactiondate
    FROM
        deel_public.fee_balance_transactions AS fbt
    INNER JOIN deel_public.invoice AS i ON fbt.invoice_id = i.id
    WHERE
        fbt.type = 'FEE_CREDIT'
        AND i.status IN ('paid', 'pending', 'processing')
        AND fbt.amount <> 0
        AND cancelled_at IS NULL
        AND fbt.created_at =:daterange
),

billing_coupon_credited_agg AS (
    SELECT
        'billing_coupon_credited' AS event_type,
        iff(nt.externalid IS NOT NULL, TRUE, FALSE) AS is_migrated,
        count(*)
    FROM
        billing_coupon_credited
    LEFT JOIN
        netsuite2.transaction
            AS nt
        ON
            nt.externalid = ('BILLING_CREDIT_COUPON_CREDITED:' || billing_coupon_credited.externalid)
            AND NOT nt._fivetran_deleted
            AND NOT nt.isreversal
            AND nt.reversaldate IS NULL
    group by all
),
client_balance_applied_on_invoice as (
    select i.id as receiptid
    from
        deel_public.client_balance_transactions as cb
    inner join deel_public.invoice as i on cb.item_id = i.id
    where
        cb.cancelled_at is NULL
        and cb.type in ('PAYMENT', 'EOR_FUNDING_PAY_OUT')
        and i.status in ('pending', 'processing', 'paid', 'refunded')
        AND cb.created_at = :daterange
),

client_balance_applied_on_invoice_agg as (
    select
        'client_balance_applied_on_invoice' as event_type,
        iff(nt.externalid is not NULL, TRUE, FALSE) as is_migrated,
        count(*)
    from
        client_balance_applied_on_invoice
    left join netsuite2.transaction as nt
        on
            client_balance_applied_on_invoice.receiptid = nt.custbodydeel_invoice_id
            and not nt._fivetran_deleted
            and not nt.isreversal
            and nt.reversaldate is NULL
            and nt.externalid like '%CLIENT_BALANCE_APPLIED_ON_INVOICE%'
    group by all
),billing_coupon_credit_allocated AS (
    SELECT fbt.id AS externalid
    FROM
        deel_public.fee_balance_transactions AS fbt
    WHERE
        fbt.type = 'DEEL_CREDIT_FUNDING'
        AND canceled_at IS NULL
        AND fbt.created_at = :daterange
    ORDER BY
        fbt.id ASC
),

billing_coupon_credit_allocated_agg AS (
    SELECT
        'billing_coupon_credit_allocated' AS event_type,
        iff(nt.externalid IS NOT NULL, TRUE, FALSE) AS is_migrated,
        count(*)

    FROM
        billing_coupon_credit_allocated
    INNER JOIN netsuite2.transaction AS nt
        ON
            nt.externalid = ('BILLING_CREDIT_COUPON_ALLOCATED:' || billing_coupon_credit_allocated.externalid)
            AND NOT nt._fivetran_deleted
            AND NOT nt.isreversal
            AND nt.reversaldate IS NULL
    GROUP BY ALL
),
client_balance_overpayment as (
    select i.id as receiptid
    from
        deel_public.client_balance_transactions as cb
    inner join deel_public.invoice as i on cb.item_id = i.id
    where
        cb.cancelled_at is null
        and cb.type = 'OVERPAYMENT'
        and i.status in ('pending', 'processing', 'paid')
        AND cb.created_at = :daterange
        and cb.amount <> 0
),

client_balance_overpayment_agg as (
    select
        'client_balance_overpayment' as event_type,
        iff(nt.externalid is not null, true, false) as is_migrated,
        count(*)

    from
        client_balance_overpayment
    left join netsuite2.transaction as nt
        on
            client_balance_overpayment.receiptid = nt.custbodydeel_invoice_id
            and not nt._fivetran_deleted
            and not nt.isreversal
            and nt.reversaldate is null
            and nt.externalid like '%CLIENT_BALANCE_OVERPAYMENT%'
    group by all
),
billing_coupon_used as (
    select
        i.id as externalid,
        fbt.organization_id as externalentityid,
        fbt.amount,
        i.currency,
        fbt.created_at as transactiondate
    from
        deel_public.fee_balance_transactions as fbt
    inner join deel_public.invoice as i on fbt.invoice_id = i.id
    where
        fbt.type = 'DEEL_CREDIT_SPENDING'
        and i.status in ('paid', 'pending', 'processing')
        and fbt.amount <> 0
        and cancelled_at is NULL
        AND fbt.created_at =:daterange
),

billing_coupon_used_agg as (
    select
        'billing_coupon_used' as event_type,
        iff(nt.externalid is not NULL, TRUE, FALSE) as is_migrated,
        count(*)
    from
        billing_coupon_used
    left join netsuite2.transaction as nt
        on
            nt.externalid = ('BILLING_CREDIT_COUPON_USED:' || billing_coupon_used.externalid)
            and not nt._fivetran_deleted
            and not nt.isreversal
            and nt.reversaldate is NULL
    group by all
),
                    unioned as (
                        select 'client_balance' as event_category, * from client_balance_refund_agg union all select 'client_balance' as event_category, * from client_balance_applied_on_withdrawal_agg union all select 'client_balance' as event_category, * from billing_credit_prepaid_agg union all select 'client_balance' as event_category, * from billing_coupon_credited_agg union all select 'client_balance' as event_category, * from client_balance_applied_on_invoice_agg union all select 'client_balance' as event_category, * from billing_coupon_credit_allocated_agg union all select 'client_balance' as event_category, * from client_balance_overpayment_agg union all select 'client_balance' as event_category, * from billing_coupon_used_agg
                    )
                    select * from unioned
                    order by 1, 2
                
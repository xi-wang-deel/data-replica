base as (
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

agg as (
    select
        'client_balance_migrated_applied_on_withdrawal' as event_type,
        iff(nt.externalid is not NULL, TRUE, FALSE) as is_migrated,
        count(*)
    from
        base
    left join netsuite2.transaction as nt
        on
            nt.custbodytms_reconciliation_id::text = base.externalid::text
            and not nt._fivetran_deleted
            and not nt.isreversal
            and nt.reversaldate is NULL
            and nt.externalid like '%CLIENT_BALANCE_APPLIED_ON_WITHDRAWAL%'
    group by all
),
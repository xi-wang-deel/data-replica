base as (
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

agg as (
    select
        'billing_credit_prepaid' as event_type,
        iff(nt.externalid is not NULL, TRUE, FALSE) as is_migrated,
        count(*)
    from base
    left join netsuite2.transaction as nt
        on
            nt.externalid = ('BILLING_CREDIT_PREPAID:' || base.externalid)
            and not nt._fivetran_deleted
            and not nt.isreversal
            and nt.reversaldate is NULL
    group by all
),
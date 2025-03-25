base as (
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

agg as (
    select
        'client_balance_applied_on_invoice' as event_type,
        iff(nt.externalid is not NULL, TRUE, FALSE) as is_migrated,
        count(*)
    from
        base
    left join netsuite2.transaction as nt
        on
            base.receiptid = nt.custbodydeel_invoice_id
            and not nt._fivetran_deleted
            and not nt.isreversal
            and nt.reversaldate is NULL
            and nt.externalid like '%CLIENT_BALANCE_APPLIED_ON_INVOICE%'
    group by all
),
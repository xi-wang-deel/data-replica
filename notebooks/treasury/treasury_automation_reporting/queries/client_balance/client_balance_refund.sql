base as (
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

agg as (
    select
        lower(base.type) as event_type,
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
            and nt.externalid like '%CLIENT_BALANCE%REFUND%'
    group by all
),

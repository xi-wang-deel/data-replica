base as (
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

agg as (
    select
        'client_balance_overpayment' as event_type,
        iff(nt.externalid is not null, true, false) as is_migrated,
        count(*)

    from
        base
    left join netsuite2.transaction as nt
        on
            base.receiptid = nt.custbodydeel_invoice_id
            and not nt._fivetran_deleted
            and not nt.isreversal
            and nt.reversaldate is null
            and nt.externalid like '%CLIENT_BALANCE_OVERPAYMENT%'
    group by all
),

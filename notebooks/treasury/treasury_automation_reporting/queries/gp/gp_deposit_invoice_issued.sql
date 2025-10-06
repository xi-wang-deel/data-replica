base as (
    select i.id as invoice_id
    from
        deel_public.invoice as i
    inner join deel_public.legalentities as le
        on
            i.recipient_legal_entity_id = le.id
            and le.deletedat is NULL
    where
        i.type = 'GP_DEPOSIT'
        and i.status in ('paid', 'pending', 'processing', 'refunded')
        and i.amount > 0
        and i.id > 0
        and COALESCE(i.issued_at, i.created_at) = :daterange
    order by
        i.id asc
),

agg as (
    select
        'gp_deposit_invoice_issued' as event_type,
        iff(nt.id is not NULL, TRUE, FALSE) as is_migrated,
        count(base.invoice_id)
    from
        base
    left join
        netsuite2.transaction as nt
        on base.invoice_id = nt.custbodydeel_invoice_id
    left join netsuite2.customlist93
        as jt on nt.custbody_deel_je_type = jt.id
            and jt.name = 'GP_DEPOSIT_INVOICE_ISSUED'
            and not nt._fivetran_deleted
            and not nt.isreversal
            and nt.reversaldate is NULL
    group by all
),
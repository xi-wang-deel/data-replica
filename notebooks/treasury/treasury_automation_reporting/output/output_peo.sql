
                    with peo_invoice_issued as (
    select i.id as externalid
    from deel_public.invoice as i
    inner join deel_public.legalentities as le
        on
            i.recipient_legal_entity_id = le.id
            and not le._fivetran_deleted
            and le.deletedat is NULL
    where
        i.deleted_at is NULL
        and i.root_invoice_id is not NULL
        and i.status in ('paid', 'processing', 'pending')
        and i.type = 'PEO'
        AND i.issued_at =:daterange
),

peo_invoice_issued_agg as (
    select
        'peo_invoice_issued' as event_type,
        iff(nt.externalid is not null, true, false) as is_migrated,
        count(*)

    from peo_invoice_issued
    left join netsuite2.transaction as nt
        on
            nt.externalid = ('PEO_INVOICE_ISSUED:' || peo_invoice_issued.externalid)
            and not nt._fivetran_deleted
            and not nt.isreversal
            and nt.reversaldate is NULL
    where nt.externalid is NULL
    group by all
),

                    unioned as (
                        select 'peo' as event_category, * from peo_invoice_issued_agg
                    )
                    select * from unioned
                    order by 1, 2
                
base as (
    with invoices as (
        select
            invoice.id as externalid,
            invoice.currency,
            invoice.paid_at as transactiondate,
            le.organizationid::text as externalentityid,
            PARSE_JSON(invoice.rates['rates']) as rates,
            COALESCE(invoice.amount, 0)
            + COALESCE(invoice.adjustment, 0) as total,
            COALESCE(invoice.due_date, invoice.issued_at) as duedate
        from invoice
        inner join contract
            on
                invoice.contract_id = contract.id
                and contract.deleted_at is null
                and contract.contract_type = 'shield_msa'
        inner join legalentities as le
            on
                invoice.recipient_legal_entity_id = le.id
                and le.organizationid not in (5295, 34305)
                and le.deletedat is null
        where
            invoice.deleted_at is null
            and invoice.status in ('paid', 'refunded')
            and invoice.contract_id > 0
            and invoice.amount > 0
            and invoice.root_invoice_id is not null
            AND invoice.paid_at = :daterange
            and invoice.id > 0
        order by invoice.id asc
    )

    select externalid::text as externalid
    from invoices
    group by 1
),

invoice_issued_client_shield_netsuite_data as (
    select *
    from netsuite2.transaction
    where not _fivetran_deleted
),

agg as (
    select
        'invoice_issued_client_shield' as event_type,
        IFF(netsuite_data.externalid is not null, true, false) as is_migrated,
        COUNT(base.externalid)
    from base
    left join invoice_issued_client_shield_netsuite_data as netsuite_data
        on
            netsuite_data.externalid
            = CONCAT('INVOICE_ISSUED_CLIENT_SHIELD:', base.externalid)
    group by all
),
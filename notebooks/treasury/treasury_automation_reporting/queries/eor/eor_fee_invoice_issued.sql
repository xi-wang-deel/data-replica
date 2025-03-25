base as (
    with eor_fee_data as (
        with fee_invoices as (
            with filtered_invoices as (
                select
                    invoice.id as externalid,
                    invoice.invoice_id as invoiceid,
                    invoice.currency,
                    invoice.amount,
                    invoice.sender_legal_entity_id as billinglegalentityid,
                    invoice.sender_legal_entity_id
                        as invoice_sender_legal_entity_id,
                    invoice.status,
                    invoice.contract_id as invoice_contract_id,
                    --for lateral joins
                    invoice.recipient_legal_entity_id,
                    COALESCE(invoice.issued_at, invoice.created_at)
                        as transactiondate,
                    invoice.rates['rates'] as rates,
                    COALESCE(invoice.due_date, invoice.issued_at) as duedate
                from
                    invoice
                where
                    COALESCE(
                        invoice.issued_at,
                        invoice.created_at
                    ) = :daterange
                    and invoice.status in (
                        'pending',
                        'processing',
                        'paid',
                        'refunded'
                    )
                    and invoice.deleted_at is NULL
                    and invoice.amount > 0
                    and invoice.contract_id in (-234, -235, -230, -243)
                    and COALESCE(
                        invoice.issued_at,
                        invoice.created_at
                    )::DATE >= '2023-08-20'
                    and invoice.id > 0
                    and not invoice._fivetran_deleted
            ),

            contract_data as (
                select
                    i.externalid,
                    COALESCE(fic.contract_id, sr.contractid) as srcontractid,
                    c.oid as contractoid
                from
                    filtered_invoices as i
                left join
                    fees_invoices_contracts as fic
                    on i.externalid = fic.invoice_id
                left join servicereports as sr on i.externalid = sr.invoiceid
                left join contract as c
                    on
                        c.id = COALESCE(fic.contract_id, sr.contractid)
                        and c.contract_type = 'eor'
                group by 1, 2, 3
            )

            select
                i.externalid,
                i.invoiceid,
                i.transactiondate,
                i.currency,
                i.rates,
                i.duedate,
                i.billinglegalentityid,
                i.invoice_sender_legal_entity_id,
                i.invoice_contract_id,
                le.organizationid::TEXT as externalentityid,
                cd.srcontractid as c_id,
                cd.contractoid
            from
                filtered_invoices as i
            inner join contract_data as cd on i.externalid = cd.externalid
            inner join
                raw.deel_public.legalentities as le
                on i.recipient_legal_entity_id = le.id
            inner join servicereports as sr
                on
                    i.externalid = sr.invoiceid
                    and sr.deletedat is NULL
                    and sr.status::TEXT in ('pending', 'processing', 'paid')
            where
                le.organizationid not in (5295, 34305)
        ),

        eor_data as (
            select
                _e.id,
                1 as priority,
                fee_invoices.externalid
            from
                raw.deel_public.eors as _e
            left join
                fee_invoices
                on
                    _e.local_collection_billing_legal_entity_id
                    = fee_invoices.invoice_sender_legal_entity_id
            union
            select
                _e.id,
                2 as priority,
                fee_invoices.externalid
            from
                raw.deel_public.eors as _e
            left join
                fee_invoices
                on
                    _e.billinglegalentityid
                    = fee_invoices.invoice_sender_legal_entity_id
            inner join raw.deel_public.eorcontracts as _ec
                on
                    fee_invoices.c_id = _ec.contractid
                    and _e.id = _ec.eorid
                    and _e.country = _ec.employmentcountry
            union
            select
                _e.id,
                3 as priority,
                fee_invoices.externalid
            from
                raw.deel_public.eors as _e
            left join
                fee_invoices
                on
                    _e.legalentityid
                    = fee_invoices.invoice_sender_legal_entity_id
            inner join raw.deel_public.eorcontracts as _ec
                on
                    fee_invoices.c_id = _ec.contractid
                    and _e.id = _ec.eorid
                    and _e.country = _ec.employmentcountry
            union
            select
                _e.id,
                4 as priority,
                fee_invoices.externalid
            from
                raw.deel_public.eors as _e
            left join deel_public.eorcontracts as _ec
                on
                    _e.id = _ec.eorid
                    and _e.country = _ec.employmentcountry
            inner join
                fee_invoices
                on _ec.contractid = fee_invoices.invoice_contract_id
        ),

        found_eor as (
            select *
            from
                eor_data qualify ROW_NUMBER() over (
                partition by
                    externalid,
                    id
                order by
                    priority
            ) = 1
        ),

        fee_invoices_with_eor as (
            select
                fee_invoices.*,
                e.netsuite_subsidiary_id::TEXT as netsuitesubsidiaryid,
                e.legalentityid::TEXT as eorlegalentityid,
                e.billinglegalentityid::TEXT as eorbillinglegalentityid,
                e.id as eorid,
                case
                    when e.isdeel then 'deel'
                    when e.isaffiliate then 'affiliate'
                    else 'partner'
                end as eortype,
                COALESCE(e.country, 'US') as country
            from
                fee_invoices
            inner join
                found_eor
                on fee_invoices.externalid = found_eor.externalid
            inner join deel_public.eors as e on found_eor.id = e.id
            where
                (
                    e.netsuite_subsidiary_id is NULL
                    or e.netsuite_subsidiary_id::TEXT not in (
                        '155',
                        '213',
                        '156'
                    )
                ) -- such case will be handled manually
                and not (
                    e.isaffiliate
                    and fee_invoices.billinglegalentityid <> 886
                )
        )

        select *
        from
            fee_invoices_with_eor
    )

    select *
    from
        eor_fee_data qualify
        ROW_NUMBER() over (
            partition by eor_fee_data.externalid
            order by
                eor_fee_data.externalid
        ) = 1 -- Snowflake equivalent for DISTINCT ON (externalId)
    order by
        eor_fee_data.externalid
),

netsuite_data_eor_fee_invoice_issued as (
    select
        nt.id as netsuite_id,
        nt.custbodydeel_invoice_id as invoice_id
    from
        netsuite2.transaction as nt
    where
        not nt._fivetran_deleted
        and nt.reversaldate is NULL
        and not nt.isreversal
        and (
            nt.externalid like '%EOR_FEE_RECOGNITION%'
            or nt.externalid like 'INVOICE_ISSUED_AUTOMATION%'
        )
),

agg as (
    select
        'eor_fee_invoice_issued' as event_type,
        IFF(
            netsuite_data_eor_fee_invoice_issued.netsuite_id is not NULL,
            TRUE,
            FALSE
        ) as is_migrated,
        COUNT(base.externalid)
    from
        base
    left join
        netsuite_data_eor_fee_invoice_issued
        on
            base.externalid::TEXT
            = netsuite_data_eor_fee_invoice_issued.invoice_id::TEXT
    group by all
),
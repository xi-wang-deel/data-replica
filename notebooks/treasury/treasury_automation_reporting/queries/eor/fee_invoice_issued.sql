 base as (
    select i.id::text as externalid
    from
        invoice as i
    inner join servicereports as sr
        on
            i.id = sr.invoiceid and abs(sr.amount) > 0
            and sr.deletedat is NULL
    inner join
        contract as c
        on
            sr.contractid = c.id
            and c.deleted_at is NULL
            and c.contract_type <> 'eor'
    left join legalentities as le on recipient_legal_entity_id = le.id
    where
        contract_id in (
            -207,
            -208,
            -232,
            -211,
            -214,
            -215,
            -221,
            -224,
            -227,
            -230,
            -225,
            -228,
            -242,
            -246,
            -243
        )
        and i.deleted_at is NULL
        and i.status in ('paid', 'refunded')
        and coalesce(i.issued_at, i.created_at) >= '2023-01-01'
        and i.id > 0
        and coalesce(le.organizationid, i.organization_id) not in (5295, 34305)
        and COALESCE(I.ISSUED_AT, I.CREATED_AT)::date = :daterange
),

netsuite_data_fee_invoice_issued as (
    select
        externalid,
        custbodydeel_invoice_id as invoice_id
    from
        netsuite2.transaction
    where
        not _fivetran_deleted
        and createddate >= '2024-01-01'
        and (
            externalid like 'FEE_INVOICE_ISSUED%'
            or externalid like 'INVOICE_ISSUED_AUTOMATION%'
        )
),

agg as (
    select
        'fee_invoice_issued' as event_type,
        iff(
            netsuite_data_fee_invoice_issued.externalid is not NULL, TRUE, FALSE
        ) as is_migrated,
        count(base.externalid)
    from
        base
    left join
        netsuite_data_fee_invoice_issued
        on base.externalid = netsuite_data_fee_invoice_issued.invoice_id
    group by all
),
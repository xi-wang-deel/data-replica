base as (
    select distinct i.id as externalid
    from
        invoice as i
    inner join legalentities as le on i.recipient_legal_entity_id = le.id
    inner join hourly_report as hr on i.id = hr.invoice_id
    where
        i.type = 'GLOBAL_PAYROLL_FEES'
        and i.amount > 0
        and i.deleted_at is NULL
        and i.status in ('paid', 'pending', 'processing', 'refunded')
        AND COALESCE(i.issued_at, i.created_at) = :daterange
    order by
        i.id
),

netsuite_base_gp_fee_invoice_issued as (
    select
        nt.id,
        custbodydeel_invoice_id as invoice_id,
        REGEXP_SUBSTR(
            nt.externalid,
            '^GP_FEE_INVOICE_ISSUED:(.+)',
            1,
            1,
            'e'
        ) as check_invoice_id
    from
        netsuite2.transaction as nt
    where
        not _fivetran_deleted
        and nt.reversal is NULL
        and check_invoice_id is not NULL
),

agg as (

    select
        'gp_fee_invoice_issued' as event_type,
        IFF(netsuite_base_gp_fee_invoice_issued.id is not NULL, TRUE, FALSE)
            as is_migrated,
        COUNT(*)
    from
        base as d
    left join
        netsuite_base_gp_fee_invoice_issued
        on d.externalid = netsuite_base_gp_fee_invoice_issued.invoice_id
    group by all
),

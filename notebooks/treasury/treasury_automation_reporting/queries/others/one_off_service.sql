base as (
    select i.id as externalid
    from
        invoice as i
    inner join contract as c on i.contract_id = c.id
    inner join legalentities as le
        on
            i.recipient_legal_entity_id = le.id
            and le.deletedat is NULL
    where
        i.type in (
            'LEGAL_CONSULTING',
            'LEGAL_EQUITY',
            'US_PAYROLL',
            'ENTITY_SETUP_SERVICE',
            'PAYGROUP'
        )
        and c.contract_type = 'one_off_service_fee'
        -- AND i.deleted_at IS NULL
        and i.status in ('paid', 'processing', 'pending', 'refunded')
        and COALESCE(i.issued_at, i.created_at) = :daterange
),


netsuite_data_one_off_service as (
    select
        nt.id,
        custbodydeel_invoice_id as invoice_id,
        coalesce(
            regexp_substr(nt.externalid, '^CONSULTING_SERVICE:(.+)', 1, 1, 'e'),
            regexp_substr(nt.externalid, '^EQUITY_SERVICE:(.+)', 1, 1, 'e'),
            regexp_substr(nt.externalid, '^US_PAYROLL_SERVICE:(.+)', 1, 1, 'e'),
            regexp_substr(
                nt.externalid, '^ENTITY_SETUP_SERVICE:(.+)', 1, 1, 'e'
            ),
            regexp_substr(nt.externalid, '^PAYGROUP_REVENUE:(.+)', 1, 1, 'e')
        ) as check_invoice_id
    from netsuite2.transaction as nt
    where
        not nt._fivetran_deleted
        and nt.reversal is NULL
        and check_invoice_id is not NULL
),

agg as (
    select
        'one_off_service' as event_type,
        iff(netsuite_data_one_off_service.id is not NULL, TRUE, FALSE)
            as is_migrated,
        count(*)

    from base
    left join
        netsuite_data_one_off_service
        on netsuite_data_one_off_service.invoice_id = base.externalid::text
    group by all
),
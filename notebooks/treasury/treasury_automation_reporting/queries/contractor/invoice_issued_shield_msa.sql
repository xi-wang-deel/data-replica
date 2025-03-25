base as (
    with old_query as (
        select invoice.id::text as externalid
        from
            invoice
        inner join invoice as ri
            on
                invoice.root_invoice_id = ri.id
                and ri.deleted_at is NULL
                and ri.shield_msa_invoice_id is not NULL
        inner join contract
            on
                invoice.contract_id = contract.id
                and contract.deleted_at is NULL
                and contract.contract_type in (
                    'time_based',
                    'ongoing_time_based',
                    'pay_as_you_go_time_based',
                    'payg_tasks',
                    'payg_milestones'
                )
        where
            invoice.deleted_at is NULL
            and invoice.status = 'paid'
            and invoice.contract_id > 0
            and invoice.amount > 0
            and invoice.root_invoice_id is not NULL
            and invoice.id > 0
            AND coalesce(invoice.issued_at, invoice.created_at) = :daterange
            and invoice.type <> 'SHIELD_DEPOSIT'
        order by
            invoice.id asc
    ),

    new_query as (
        select invoice.id::text as externalid
        from
            invoice
        inner join hourly_report as hr
            on
                invoice.id = hr.shield_source_invoice_id
                and hr.deleted_at is NULL
                and hr.type in ('deposit', 'management_fee', 'shield_service')
        inner join contract
            on
                invoice.contract_id = contract.id
                and contract.deleted_at is NULL
                and contract.contract_type in (
                    'time_based',
                    'ongoing_time_based',
                    'pay_as_you_go_time_based',
                    'payg_tasks',
                    'payg_milestones'
                )
        where
            invoice.deleted_at is NULL
            and invoice.status in ('paid', 'refunded')
            and invoice.contract_id > 0
            and invoice.amount > 0
            and invoice.id > 0
            AND coalesce(invoice.issued_at, invoice.created_at) = :daterange
            and invoice.type <> 'SHIELD_DEPOSIT'
        order by
            invoice.id asc
    )

    select *
    from
        old_query
    union all
    select *
    from
        new_query
),

invoice_issued_shield_msa_netsuite_data as (
    select
        externalid,
        journaltype
    from
        netsuite2.transaction
    where
        not _fivetran_deleted
        and externalid like '%INVOICE_ISSUED_SHIELD_MSA%'
),

agg as (
    select
        'invoice_issued_shield_msa' as event_type,
        iff(netsuite_data.externalid is not NULL, TRUE, FALSE) as is_migrated,
        count(base.externalid)
    from
        base
    left join invoice_issued_shield_msa_netsuite_data as netsuite_data
        on netsuite_data.externalid = concat(
            'INVOICE_ISSUED_SHIELD_MSA:',
            base.externalid
        )
    group by all
),
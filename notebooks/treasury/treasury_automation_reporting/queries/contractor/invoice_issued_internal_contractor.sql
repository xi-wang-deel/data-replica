base as (
    with invoices as (
        select
            invoice.id::TEXT as "externalId",
            invoice.contractor_id::TEXT as "externalEntityId",
            invoice.currency as "currency",
            invoice.paid_at as "transactionDate",
            p.user_id as "userId",
            hp.organization_id as "organizationId",
            COALESCE(invoice.due_date, invoice.issued_at) as "dueDate",
            COALESCE(invoice.amount, 0)
            + COALESCE(invoice.adjustment, 0) as total
        from invoice
        inner join legalentities as le
            on
                invoice.recipient_legal_entity_id = le.id
                and le.organizationid = 3536
        inner join contract
            on
                invoice.contract_id = contract.id
                and contract.deleted_at is NULL
                and contract.contract_type in
                (
                    'time_based',
                    'ongoing_time_based',
                    'pay_as_you_go_time_based',
                    'payg_tasks', 'payg_milestones'
                )
        inner join profile as p on invoice.contractor_id = p.id
        inner join
            hris_profiles as hp
            on
                contract.hris_profile_id = hp.id
                and hp.organization_id = 3536
                and not hp._fivetran_deleted
        inner join invoice as ri
            on
                invoice.root_invoice_id = ri.id and ri.deleted_at is NULL
                and ri.shield_msa_invoice_id is NULL
        where
            invoice.deleted_at is NULL
            and invoice.status = 'paid'
            and invoice.contract_id > 0
            and invoice.amount > 0
            and invoice.root_invoice_id is not NULL
            AND invoice.PAID_AT = :daterange
    )

    select *
    from invoices
),

netsuite_base_invoice_issued_internal_contractor as (
    select externalid
    from netsuite2.transaction
    where
        not _fivetran_deleted
        and externalid like '%INVOICE_ISSUED_INTERNAL_CONTRACTOR%'
),

agg as (
    select
        'invoice_issued_internal_contractor' as event_type,
        IFF(
            netsuite_base_invoice_issued_internal_contractor.externalid is not NULL,
            TRUE,
            FALSE
        ) as is_migrated,
        COUNT(*)
    from base
    left join
        netsuite_base_invoice_issued_internal_contractor
        on
            netsuite_base_invoice_issued_internal_contractor.externalid
            = CONCAT('INVOICE_ISSUED_INTERNAL_CONTRACTOR:', base."externalId")
    group by all
),
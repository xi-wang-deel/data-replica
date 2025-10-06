base as (
    with invoices as (
        select
            invoice.id::text as externalid,
            le.organizationid::text as organizationid,
            invoice.type,
            invoice.contract_id,
            contract.contract_type as contracttype,
            p.user_id as userid,
            COALESCE(invoice.due_date, invoice.issued_at) as duedate,
            (
                select COUNT(*)
                from eors as e
                where
                    e.userid = p.id
                    and (e.isdeel or e.isaffiliate)
            ) as deelaffeor_count
        from invoice
        inner join invoice as ri
            on
                invoice.root_invoice_id = ri.id and ri.deleted_at is NULL
                and ri.shield_msa_invoice_id is NULL
        inner join legalentities as le
            on
                invoice.recipient_legal_entity_id = le.id
                and le.organizationid not in (5295, 34305)
        inner join profile as p on invoice.contractor_id = p.id
        inner join contract
            on
                invoice.contract_id = contract.id
                and contract.deleted_at is NULL
                and invoice.deleted_at is NULL
                and invoice.status in ('paid', 'refunded')
                and invoice.contract_id > 0
                and invoice.amount > 0
                and invoice.root_invoice_id is not NULL
                and invoice.PAID_AT = :daterange
                and invoice.type not in ('EOR_FUNDING_STATEMENT')
    ),

    hris_data as (
        select
            con.id,
            case
                when _prof.organization_id = 3536 then 'deel'
                else 'suppliers'
            end as org_type
        from
            hris_profiles as _prof
        inner join (
            select
                prof.id,
                MIN(hos.organization_id) as organization_id
            from
                hris_positions as pos
            inner join
                hris_profiles as prof
                on pos.hris_profile_id = prof.oid and not prof._fivetran_deleted
            inner join
                hris_teams as ht
                on pos.hris_team_id = ht.id and not ht._fivetran_deleted
            inner join
                hris_org_structures as hos
                on
                    ht.hris_org_structure_id = hos.id
                    and not hos._fivetran_deleted
            where
                not pos._fivetran_deleted
                and hos.organization_id in (3536, 72564)
                and hos.name in (
                    'Finance Department', 'Department', 'Org Department'
                )
            group by
                1
        ) as deel_profiles on _prof.id = deel_profiles.id
        inner join contract as con on deel_profiles.id = con.hris_profile_id
    )

    select *
    from invoices
    left join hris_data on invoices.contract_id = hris_data.id
    where
        (
            hris_data.id is NULL
            or invoices.organizationid::int not in (3536, 72564)
        )
        and (invoices.contracttype in (
            'time_based',
            'ongoing_time_based',
            'pay_as_you_go_time_based',
            'payg_tasks',
            'payg_milestones'
        ) or (invoices.contracttype = 'eor' and invoices.deelaffeor_count = 0))
),

netsuite_data_invoice_issued_client_contractor as (
    select externalid
    from netsuite2.transaction
    where
        not _fivetran_deleted
        and externalid like '%INVOICE_ISSUED_CLIENT_CONTRACTOR%'
),

agg as (
    select
        'invoice_issued_client_contractor' as event_type,
        IFF(nsd.externalid is not NULL, TRUE, FALSE) as is_migrated,
        COUNT(base.externalid)
    from base
    left join
        netsuite_data_invoice_issued_client_contractor as nsd
        on
            nsd.externalid
            = CONCAT('INVOICE_ISSUED_CLIENT_CONTRACTOR:', base.externalid)
    group by all
),
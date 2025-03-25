base as (
    with invoices as (
        select
            invoice.id::text as externalid,
            invoice.contract_id,
            p.user_id as userid
        from
            invoice
        inner join profile as p on invoice.contractor_id = p.id
        inner join legalentities as le
            on
                invoice.recipient_legal_entity_id = le.id
                and le.organizationid = 72564
        where
            invoice.deleted_at is null
            and invoice.status = 'paid'
            and invoice.contract_id > 0
            and invoice.amount > 0
            and invoice.root_invoice_id is not null
            and invoice.PAID_AT = :daterange
            and invoice.recipient_legal_entity_id = 58878
            and invoice.id > 0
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
                min(hos.organization_id) as organization_id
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

    select invoices.externalid
    from
        invoices
    left join hris_data on invoices.contract_id = hris_data.id
    where
        hris_data.org_type = 'suppliers'
),

netsuite_data_invoice_issued_vendor as (
    select externalid
    from
        netsuite2.transaction
    where
        not _fivetran_deleted
        and externalid like 'INVOICE_ISSUED_VENDOR:%'
),

agg as (
    select
        'invoice_issued_vendor' as event_type,
        iff(
            netsuite_data_invoice_issued_vendor.externalid is not null,
            true,
            false
        ) as is_migrated,
        count(base.externalid)
    from
        base
    left join netsuite_data_invoice_issued_vendor
        on netsuite_data_invoice_issued_vendor.externalid = concat(
            'INVOICE_ISSUED_VENDOR:',
            base.externalid
        )
    group by all
),
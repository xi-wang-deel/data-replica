base as (
    with r as (
        select
            re.id,
            pf.invoice_id as payrolleventexternalid,
            p.global_payroll_contract_id as gpcontractid,
            ft.financialaccountid
        from
            deel_treasury.reconciliations as re
        inner join deel_treasury.financial_transactions as ft
            on
                re.id = ft.reconciliationid
                and ft.deletedat is null
        inner join deel_public.payslips as p on re.deelplatformid = p.id
        inner join payroll_funding as pf
            on
                p.payroll_event_external_id = pf.payroll_event_external_id
                and pf.deleted_at is null
        where
            re.isreconciled
            and re.deletedat is null
            and re.deelplatformtype = 'Payslip'
            and re.id > 0
            AND ft.createdat = :daterange
        order by
            re.id
    )

    select r.id::text as externalid
    from
        r
    left join deel_treasury.reconciliations as incoming_r
        on
            r.id = incoming_r.receiverid
            and incoming_r.isreconciled
            and incoming_r.deletedat is null
    inner join deel_treasury.financial_accounts as paying_fa
        on
            r.financialaccountid = paying_fa.id
            and paying_fa.deletedat is null
    inner join deel_treasury.deel_legal_entities as paying_dle
        on
            paying_fa.deellegalentityid = paying_dle.id
            and paying_dle.deletedat is null
    inner join legalentities as paying_le
        on
            paying_dle.platformlegalentityid = paying_le.id
            and paying_le.deletedat is null
    inner join invoice as i
        on
            r.payrolleventexternalid = i.id
            and i.deleted_at is null
    inner join contract as c
        on
            r.gpcontractid = c.id
            and c.deleted_at is null
    inner join
        legalentities as funding_le
        on i.sender_legal_entity_id = funding_le.id
    inner join deel_treasury.deel_legal_entities
        as funding_dle on funding_le.id = funding_dle.platformlegalentityid
    and funding_dle.deletedat is null
),

netsuite_base_gp_payout as (
    select
        nt.id,
        custbodytms_reconciliation_id as reconciliation_id,
        coalesce(
            regexp_substr(
                nt.externalid,
                '^GP_PAYOUT:(.+)',
                1,
                1,
                'e'
            ),
            regexp_substr(
                nt.externalid,
                '^EMBEDDED_PAYROLL_PAYOUT:(.+)',
                1,
                1,
                'e'
            ),
            regexp_substr(
                nt.externalid,
                '^GP_PAYOUT_REVERSAL:(.+)',
                1,
                1,
                'e'
            ),
            regexp_substr(
                nt.externalid,
                '^GP_PAYOUT_IC_PARENT:(.+)',
                1,
                1,
                'e'
            ),
            regexp_substr(
                nt.externalid,
                '^GP_PAYOUT_IC_PARENT_REVERSAL:(.+)',
                1,
                1,
                'e'
            ),
            regexp_substr(
                nt.externalid,
                '^GP_PAYOUT_IC_SUBSIDIARY:(.+)',
                1,
                1,
                'e'
            ),
            regexp_substr(
                nt.externalid,
                '^GP_PAYOUT_IC_SUBSIDIARY_REVERSAL:(.+)',
                1,
                1,
                'e'
            )
        ) as check_reconciliation_id
    from
        netsuite2.transaction as nt
    where
        not _fivetran_deleted
        and nt.reversal is null
        and check_reconciliation_id is not null
),

agg as (
    select
        'gp_payout' as event_type,
        iff(netsuite_base_gp_payout.id is not null, true, false) as is_migrated,
        count(distinct r.externalid)
    from
        base as r
    left join
        netsuite_base_gp_payout
        on r.externalid = netsuite_base_gp_payout.reconciliation_id
    group by all
),
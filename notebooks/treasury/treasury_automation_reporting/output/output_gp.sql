
                    with gp_deposit_invoice_issued as (
    select i.id as invoice_id
    from
        deel_public.invoice as i
    inner join deel_public.legalentities as le
        on
            i.recipient_legal_entity_id = le.id
            and le.deletedat is NULL
    where
        i.type = 'GP_DEPOSIT'
        and i.status in ('paid', 'pending', 'processing', 'refunded')
        and i.amount > 0
        and i.id > 0
        and COALESCE(i.issued_at, i.created_at) = :daterange
    order by
        i.id asc
),

gp_deposit_invoice_issued_agg as (
    select
        'gp_deposit_invoice_issued' as event_type,
        iff(nt.id is not NULL, TRUE, FALSE) as is_migrated,
        count(gp_deposit_invoice_issued.invoice_id)
    from
        gp_deposit_invoice_issued
    left join
        netsuite2.transaction as nt
        on gp_deposit_invoice_issued.invoice_id = nt.custbodydeel_invoice_id
    left join netsuite2.customlist93
        as jt on nt.custbody_deel_je_type = jt.id
            and jt.name = 'GP_DEPOSIT_INVOICE_ISSUED'
            and not nt._fivetran_deleted
            and not nt.isreversal
            and nt.reversaldate is NULL
    group by all
),gp_fee_invoice_issued as (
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

netsuite_gp_fee_invoice_issued_gp_fee_invoice_issued as (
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

gp_fee_invoice_issued_agg as (

    select
        'gp_fee_invoice_issued' as event_type,
        IFF(netsuite_gp_fee_invoice_issued_gp_fee_invoice_issued.id is not NULL, TRUE, FALSE)
            as is_migrated,
        COUNT(*)
    from
        gp_fee_invoice_issued as d
    left join
        netsuite_gp_fee_invoice_issued_gp_fee_invoice_issued
        on d.externalid = netsuite_gp_fee_invoice_issued_gp_fee_invoice_issued.invoice_id
    group by all
),
gp_payout as (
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

netsuite_gp_payout_gp_payout as (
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

gp_payout_agg as (
    select
        'gp_payout' as event_type,
        iff(netsuite_gp_payout_gp_payout.id is not null, true, false) as is_migrated,
        count(distinct r.externalid)
    from
        gp_payout as r
    left join
        netsuite_gp_payout_gp_payout
        on r.externalid = netsuite_gp_payout_gp_payout.reconciliation_id
    group by all
),
                    unioned as (
                        select 'gp' as event_category, * from gp_deposit_invoice_issued_agg union all select 'gp' as event_category, * from gp_fee_invoice_issued_agg union all select 'gp' as event_category, * from gp_payout_agg
                    )
                    select * from unioned
                    order by 1, 2
                
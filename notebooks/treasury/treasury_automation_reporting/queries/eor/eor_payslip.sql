base as (
    select r.id::text as externalid
    from deel_treasury.reconciliations as r
    inner join deel_treasury.financial_transactions as ft
        on
            r.id = ft.reconciliationid
            and ft.deletedat is NULL
    inner join payslips as p
        on
            r.deelplatformid = p.id
            and p.deletedat is NULL
    inner join eorcontracts as ec on p.eorcontractid = ec.id
    inner join eors as e on ec.eorid = e.id and e.isdeel
    inner join deel_treasury.deel_legal_entities as billing_dle
        on
            e.netsuite_subsidiary_id = billing_dle.netsuite_id
            and billing_dle.deletedat is NULL
    inner join legalentities as billing_le
        on
            billing_dle.platform_legal_entity_id = billing_le.id
            and billing_le.deletedat is NULL
    inner join deel_treasury.financial_accounts as paying_fa
        on
            ft.financialaccountid = paying_fa.id and paying_fa.deletedat is NULL
    left join deel_treasury.deel_legal_entities as paying_dle
        on
            paying_fa.deellegalentityid = paying_dle.id
            and paying_dle.deletedat is NULL
    left join legalentities as paying_le
        on
            paying_dle.platform_legal_entity_id = paying_le.id
            and paying_le.deletedat is NULL
    where
        r.isreconciled
        and r.deletedat is NULL
        and r.deelplatformtype = 'Payslip'
        aND ft.createdat = :daterange
        and e.id not in (1554)
        and paying_fa.id not in (1876)
        -- We only support intercompany flow if deel inc is one of the parties
        and not (
            billing_le.id != paying_le.id
            and billing_dle.netsuite_id != 3
            and billing_dle.netsuite_id != 3
        )
        and ft.createdat = :daterange

    group by r.id
),

netuite_data_eor_payslip as (
    select
        externalid,
        custbodytms_reconciliation_id as reconciliation_id
    from netsuite2.transaction
    where
        not _fivetran_deleted
        and externalid like 'EOR_PAYSLIP%'
),

agg as (
    select
        'eor_payslip' as event_type,
        iff(netuite_data_eor_payslip.externalid is not NULL, TRUE, FALSE)
            as is_migrated,
        count(*)
    from base
    left join
        netuite_data_eor_payslip
        on base.externalid = netuite_data_eor_payslip.reconciliation_id
    group by all
),

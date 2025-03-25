base as (
    with reconciliations as (
        select
            r.deelplatformid::text as externalid,
            r.id as reconid
        from deel_treasury.reconciliations as r
        inner join deel_treasury.financial_transactions as ft
            on
                r.id = ft.reconciliationid
                and ft.deletedat is null
                and ft.financialaccountid not in (127, 3108, 6192, 2285)
        inner join deel_treasury.financial_accounts as fa
            on
                ft.financialaccountid = fa.id
                and fa.deletedat is null
                and fa.netsuiteaccountid not in
                (
                    3272, 2718, 1533, 1528, 1489, 1505, 2446, 3273, 3872,
                    1502, 1503, 1513, 1515, 1540, 2679, 2872, 3171, 2459,
                    2873, 1493, 2677, 3449, 1496
                )
        inner join deel_treasury.deel_legal_entities as dle
            on fa.deellegalentityid = dle.id
        inner join withdrawal as w1
            on
                r.deelplatformid = w1.id
                and w1.purpose = 'contractor_payment'
        inner join transaction as t on w1.internal_tx_id = t.id
        inner join profile as pr on t.user_id = pr.id
        left join deel_payments.payment as p
            on
                p.client_ref = t.id::text
                and p.deleted_at is null
        where
            r.isreconciled
            and r.deletedat is null
            and (
                r.deelplatformtype = 'Withdrawal'
                and ft.direction = 'OUTGOING'
            )
            and ft.createdat = :daterange
            and r.id > 0
            and not r._fivetran_deleted
            and not ft._fivetran_deleted
    )

    select *
    from reconciliations
),

netsuite_data_contractor_withdrawal_request as (
    select
        custbodytms_reconciliation_id as reconciliation_id,
        REGEXP_SUBSTR(
            nt.externalid,
            '^CONTRACTOR_WITHDRAWAL_REQUEST:(.+)',
            1,
            1,
            'e'
        ) as check_fin_tran_id
    from netsuite2.transaction as nt
    where
        not nt._fivetran_deleted
        and nt.reversal is null
        and check_fin_tran_id is not null
),

agg as (
    select
        'contractor_withdrawal_request' as event_type,
        IFF(
            nsd1.check_fin_tran_id is null and nsd2.check_fin_tran_id is null,
            false,
            true
        ) as is_migrated,
        COUNT(rd.externalid)

    from base as rd
    left join
        netsuite_data_contractor_withdrawal_request as nsd1
        on rd.externalid = nsd1.check_fin_tran_id
    left join
        netsuite_data_contractor_withdrawal_request as nsd2
        on rd.reconid = nsd2.check_fin_tran_id
    where rd.externalid is not null
    group by all
),
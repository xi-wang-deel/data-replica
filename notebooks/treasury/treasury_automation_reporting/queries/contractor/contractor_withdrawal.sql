base as (
    with reconciliations as (
        select
            r.id as externalid
        from
            deel_treasury.reconciliations r
            join deel_treasury.financial_transactions ft on ft.reconciliationid = r.id
            and ft.deletedat is null
            and ft.financialaccountid not in (127, 3108, 6192, 2285)
            join deel_treasury.financial_accounts fa on ft.financialaccountid = fa.id
            and fa.deletedat is null
            and fa.netsuiteaccountid not in (
                3272,
                2718,
                1533,
                1528,
                1489,
                1505,
                2446,
                3273,
                3872,
                1502,
                1503,
                1513,
                1515,
                1540,
                2679,
                2872,
                3171,
                2459,
                2873,
                1493,
                2677,
                3449,
                1496
            )
            join DEEL_TREASURY.DEEL_LEGAL_ENTITIES dle on fa.DEELLEGALENTITYID = dle.id
            join withdrawal w1 on r.deelplatformid = w1.id
            and w1.purpose = 'contractor_payment'
            join transaction t on w1.internal_tx_id = t.id
            join profile pr on pr.id = t.user_id
            left join deel_payments.PAYMENT p on p.client_ref = t.id::text
            and p.deleted_at is null
        where
            r.isreconciled
            and r.DELETEDAT is null
            and (
                r.deelplatformtype = 'Withdrawal'
                and ft.direction = 'OUTGOING'
            )
            and ft.createdat = :daterange
            and r.id > 0
            and not r._FIVETRAN_DELETED
            and not ft._FIVETRAN_DELETED
        UNION
        select
            r.id as externalid
        from
            deel_treasury.reconciliations r
            join deel_treasury.reconciliations outgoing_r on outgoing_r.receiverid = r.id
            and outgoing_r.isreconciled
            and outgoing_r.deletedat is null
            and outgoing_r.deelplatformtype = 'Withdrawal'
            and outgoing_r.deelplatformid is not null
            join deel_treasury.financial_transactions outgoing_ft on outgoing_ft.reconciliationid = outgoing_r.id
            and outgoing_ft.deletedat is null
            and outgoing_ft.financialaccountid <> 127
            and outgoing_ft.createdat = :daterange
            and outgoing_ft.direction = 'OUTGOING'
            join deel_treasury.financial_transactions ft on ft.reconciliationid = r.id
            and ft.deletedat is null
            and ft.financialaccountid <> 127
            join deel_treasury.financial_accounts fa on ft.financialaccountid = fa.id
            and fa.deletedat is null
            and fa.netsuiteaccountid not in (
                3272,
                2718,
                1533,
                1528,
                1489,
                1505,
                2446,
                3273,
                3872,
                1502,
                1503,
                1513,
                1515,
                1540,
                2679,
                2872,
                3171,
                2459,
                2873,
                1493,
                2677,
                3449,
                1496
            )
            join DEEL_TREASURY.DEEL_LEGAL_ENTITIES dle on fa.DEELLEGALENTITYID = dle.id
            join withdrawal w2 on outgoing_r.deelplatformid = w2.id
            and w2.purpose = 'contractor_payment'
            join transaction t on w2.internal_tx_id = t.id
            join profile pr on pr.id = t.user_id
            left join deel_payments.PAYMENT p on p.client_ref = t.id::text
            and p.deleted_at is null
        where
            r.isreconciled
            and r.DELETEDAT is null
            and (
                ft.direction = 'INCOMING'
                and r.type = 'Returned'
                and outgoing_r.id is not null
                and outgoing_ft.id is not null
            )
            and ft.createdat >= '2024-04-01'
            AND ft.createdat < '2024-07-01'
            and r.id > 0
            and not r._FIVETRAN_DELETED
            and not ft._FIVETRAN_DELETED
        order by
            externalid asc
    )
    SELECT
        *
    FROM
        reconciliations r
),
netsuite_data_contractor_withdrawal as (
    SELECT
        coalesce(
            REGEXP_SUBSTR(
                nt.externalid,
                '^CONTRACTOR_WITHDRAWAL_FAILED_PAYMENT:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^INTERNAL_CONTRACTOR_WITHDRAWAL:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^INTERNAL_VENDOR_WITHDRAWAL:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CONTRACTOR_WITHDRAWAL:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CONTRACTOR_WITHDRAWAL_PAYMENT:(.+)',
                1,
                1,
                'e'
            )
        ) AS check_fin_tran_id,
        custbodytms_reconciliation_id as reconciliation_id
    FROM
        NETSUITE2.TRANSACTION nt
    where
        not nt._fivetran_deleted
        and nt.reversal is null
        and check_fin_tran_id is not null
),
agg as (
    SELECT
    'contractor_withdrawal' as event_type,
    iff(nsd.reconciliation_id is not null, true, false) as is_migrated,
    COUNT(rd.externalid)
    FROM
        base rd
        LEFT JOIN netsuite_data_contractor_withdrawal nsd ON nsd.reconciliation_id::text = rd.externalid::text
    group by all
),
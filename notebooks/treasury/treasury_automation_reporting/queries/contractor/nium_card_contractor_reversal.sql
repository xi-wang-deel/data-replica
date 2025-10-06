base as (
    select r.id::text as externalid
    from deel_treasury.reconciliations as r
    inner join deel_treasury.financial_transactions as ft
        on
            r.id = ft.reconciliationid
            and ft.deletedat is null
    inner join transaction as t on r.deelplatformid = t.id
    inner join deel_cards.transactions as ct on t.deel_card_tx_id = ct.id
    inner join
        deel_cards.users as u
        on ct.userid = u.id and u.serviceid = 4 and u.deletedat is null
    inner join profile as p on p.id = u.reference::int
    where
        r.isreconciled
        and r.deelplatformtype = 'Transaction'
        and r.reconciliationengineclass = 'DeelCardRefundReconciliation'
        and r.deletedat is null
        and ft.direction = 'INCOMING'
        and ft.financialaccountid in (127, 3108, 6192, 2285)
        and ft.CREATEDAT = :daterange
        and r.id > 0

    order by r.id asc
),

netsuite_nium_card_contractor_reversal as (
    select externalid
    from netsuite2.transaction
    where
        not _fivetran_deleted
        and externalid like '%NIUM_CARD_CONTRACTOR_REVERSAL%'
),

agg as (
    select
        'nium_card_contractor_reversal' as event_type,
        iff(netsuite_data.externalid is not null, true, false) as is_migrated,
        count(base.externalid)
    from base
    left join
        netsuite_nium_card_contractor_reversal as netsuite_data
        on
            netsuite_data.externalid
            = concat('NIUM_CARD_CONTRACTOR_REVERSAL:', base.externalid)
    group by all
),
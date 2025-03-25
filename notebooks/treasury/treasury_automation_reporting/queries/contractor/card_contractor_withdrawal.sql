base as (
    select r.id as externalid
    from deel_treasury.reconciliations as r
    inner join deel_treasury.financial_transactions as ft
        on
            r.id = ft.reconciliationid
            and ft.deletedat is null
    inner join withdrawal as w on r.deelplatformid = w.id
    inner join transaction as t
        on
            w.internal_tx_id = t.id
            and t.deleted_at is null
    inner join profile as p on t.user_id = p.id
    where
        r.isreconciled
        and r.deelplatformtype = 'Withdrawal'
        and r.reconciliationengineclass = 'DeelCardReconciliation'
        and r.deletedat is null
        and ft.financialaccountid = 127
        and ft.direction = 'OUTGOING'
        and r.id > 0
        and ft.CREATEDAT = :daterange
    order by r.id asc
),

netsuite_data_card_contractor_withdrawal as (
    select externalid
    from netsuite2.transaction
    where
        externalid like '%CARD_CONTRACTOR_WITHDRAWAL_PAYMENT%'
        and not _fivetran_deleted
),

agg as (
    select
        'nium_card_contractor_withdrawal' as event_type,
        iff(netsuite_data.externalid is not null, true, false) as is_migrated,
        count(base.externalid)
    from base
    left join
        netsuite_data_card_contractor_withdrawal as netsuite_data
        on
            netsuite_data.externalid
            = concat('CARD_CONTRACTOR_WITHDRAWAL_PAYMENT:', base.externalid)
    where netsuite_data.externalid is null
    group by all
),
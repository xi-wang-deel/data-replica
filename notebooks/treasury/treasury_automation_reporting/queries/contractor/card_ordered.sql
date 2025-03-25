base as (
    with reconciliations as (
        select r.id::text as externalid
        from deel_treasury.reconciliations as r
        inner join
            deel_treasury.financial_transactions as ft
            on r.id = ft.reconciliationid
        inner join deel_cards.cards as c on r.deelplatformid = c.id
        inner join
            deel_cards.users as u
            on c.userid = u.id and u.serviceid = 4 and u.deletedat is null
        inner join profile as p on p.id = u.reference::int
        where
            r.isreconciled
            and r.explanation in
            (
                'Deel Corporate Card delivery fee',
                'Deel Corporate New Card issuance fee'
            )
            and r.reconciliationengineclass = 'DeelCardFeeReconciliation'
            and r.deelplatformtype = 'Deel Card'
            and r.deletedat is null
            and ft.deletedat is null
            and ft.createdat = :daterange
            and r.id > 0
        order by r.id asc
    )

    select r.externalid
    from reconciliations as r
),

card_ordered_netsuite_data as (
    select externalid
    from netsuite2.transaction
    where not _fivetran_deleted and externalid like '%CARD_ORDERED%'
),

agg as (
    select
        'card_ordered' as event_type,
        iff(netsuite_data.externalid is not null, true, false) as is_migrated,
        count(*)

    from base
    left join card_ordered_netsuite_data as netsuite_data
        on netsuite_data.externalid = concat('CARD_ORDERED:', base.externalid)
    group by all
),
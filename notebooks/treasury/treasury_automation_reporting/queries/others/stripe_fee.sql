base as (
    select r.id as externalId
    from deel_treasury.reconciliations as r
    inner join
        deel_treasury.financial_transactions as ft
        on r.id = ft.reconciliationid and ft.deletedat is NULL
    inner join deel_treasury.financial_accounts as fa
        on
            ft.financialaccountid = fa.id
            and fa.deletedat is NULL
            and fa.id not in (3978)
    inner join deel_treasury.deel_legal_entities as dle
        on
            fa.deellegalentityid = dle.id
            and dle.deletedat is NULL
            and dle.id not in (1419)
    where
        r.deletedat is NULL
        and r.isreconciled
        and ft.provider = 'stripe'
        and r.explanation = 'stripe_fee'
        and not r._fivetran_deleted
        AND ft.createdat =:daterange

),

agg as (
    select
        'stripe_fee' as event_type,
        iff(nt.externalid is not NULL, TRUE, FALSE) as is_migrated,
        count(distinct base.externalId)
    from
        base
    left join netsuite2.transaction as nt
        on
            nt.externalid = ('STRIPE_FEE:' || base.externalid)
            and not nt._fivetran_deleted
            and not nt.isreversal
            and nt.reversaldate is NULL
    group by all
),

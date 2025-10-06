base as (
    select r.id::text as externalid
    from
        deel_public.invoice as i
    inner join deel_treasury.reconciliations as r
        on
            i.id = r.deelplatformid
            and r.isreconciled
    inner join deel_treasury.financial_transactions as ft
        on
            r.id = ft.reconciliationid
            and ft.deletedat is NULL
    left join
        deel_public.eor_deposit_refunds as edr
        on i.id = edr.refund_statement_id
    inner join deel_treasury.financial_accounts as fa
        on
            ft.financialaccountid = fa.id
            and fa.deletedat is NULL
    inner join
        deel_treasury.deel_legal_entities as dle
        on fa.deellegalentityid = dle.id
    where
        r.isreconciled
        and r.deletedat is NULL
        and r.deelplatformtype = 'ClientRefund'
        --AND edr.id IS NULL -- not a eor refund
        -- amount is close to the payment amount, bigger amount done manually
        and abs(ft.amount - abs(i.payment_amount)) < 10
        and ft.direction = 'OUTGOING'
        and ft.createdat = :daterange
    union
    select r.id::text as externalid
    from
        withdrawal as w
    inner join deel_treasury.reconciliations as r
        on
            w.id = r.deelplatformid
            and r.deelplatformtype = 'Withdrawal'
            and r.isreconciled
    inner join deel_treasury.financial_transactions as ft
        on
            r.id = ft.reconciliationid
            and ft.deletedat is NULL
    inner join transaction as t on w.internal_tx_id = t.id
    inner join deel_treasury.financial_accounts as fa
        on
            ft.financialaccountid = fa.id
            and fa.deletedat is NULL
    inner join
        deel_treasury.deel_legal_entities as dle
        on fa.deellegalentityid = dle.id
    left join
        client_balance_transactions as cb
        on
            w.id = cb.item_id
            and cb.cancelled_at is NULL
            and cb.type = 'WITHDRAWAL'
    where
        r.isreconciled
        and r.deletedat is NULL
        and r.deelplatformtype = 'Withdrawal'
        and w.purpose = 'client_refund'
        and ft.direction = 'OUTGOING'
        and ft.createdat = :daterange
        and cb.id is NULL
),

netsuite_data_client_refund as (
    select
        nt.id as netsuite_id,
        nt.custbodytms_reconciliation_id as rec_id
    from
        netsuite2.transaction as nt
    where
        not nt._fivetran_deleted
        and nt.reversaldate is NULL
        and not nt.isreversal
        and nt.externalid like '%REFUND%'
),

agg as (

    select
        'client_refund' as event_type,
        iff(netsuite_data_client_refund.netsuite_id is not NULL, TRUE, FALSE)
            as is_migrated,
        count(base.externalid)
    from
        base
    left join
        netsuite_data_client_refund
        on base.externalid = netsuite_data_client_refund.rec_id
    group by all
),
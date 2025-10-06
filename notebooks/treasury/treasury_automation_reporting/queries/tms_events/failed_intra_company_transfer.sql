base as (
    with fa as (
        select
            _fa.id,
            _fa.netsuiteaccountid,
            _fa.deellegalentityid,
            dle.netsuite_id as entitynetsuiteid
        from
            deel_treasury.financial_accounts as _fa
        inner join deel_treasury.deel_legal_entities as dle
            on
                _fa.deellegalentityid = dle.id
                and dle.deletedat is NULL
        where
            _fa.deletedat is NULL
            and _fa.deellegalentityid in (2, 54, 743)
            and _fa.id <> 127
    )

    select
        sender_recon.id as externalid,
        sender_tx.amount as senderamount,
        sender_acc.netsuiteaccountid,
        sender_tx.currency,
        sender_tx.createdat as transactiondate,
        sender_acc.entitynetsuiteid,
        sender_tx.usdamount as senderusdamount,
        sender_tx.providerrate as senderfxrate,
        receiver_recon.id as receiverreconciliationid,
        receiver_tx.amount as receiveramount,
        receiver_tx.usdamount as receiverusdamount,
        receiver_tx.createdat as receivertxdate,
        COALESCE(sender_tx.fee, 0) as senderfee,
        COALESCE(receiver_tx.fee, 0) as receiverfee
    from
        deel_treasury.reconciliations as sender_recon
    inner join deel_treasury.financial_transactions as sender_tx
        on
            sender_recon.id = sender_tx.reconciliationid
            and sender_tx.deletedat is NULL
    inner join fa as sender_acc on sender_tx.financialaccountid = sender_acc.id
    inner join deel_treasury.reconciliations as receiver_recon
        on
            sender_recon.receiverid = receiver_recon.id
            and receiver_recon.deletedat is NULL
            and receiver_recon.isreconciled
    inner join deel_treasury.financial_transactions as receiver_tx
        on
            receiver_recon.id = receiver_tx.reconciliationid
            and receiver_tx.deletedat is NULL
            and sender_tx.currency = receiver_tx.currency
            and sender_tx.financialaccountid = receiver_tx.financialaccountid
    where
        sender_recon.isreconciled
        and sender_recon.receiverid is not NULL
        and sender_recon.deelplatformtype is NULL
        and sender_recon.type in ('Inter-Account', 'Inter-Company')
        and sender_recon.deletedat is NULL
        and sender_recon.id > 0
        and sender_tx.createdat::date = :daterange
    order by
        sender_recon.id asc
),

agg as (
    select
        'failed_intra_company_transfer' as event_type,
        IFF(je.id is not NULL, TRUE, FALSE) as is_migrated,
        COUNT(*)
    from
        base
    left join netsuite2.transaction as je
        on
            je.custbodytms_reconciliation_id::text = base.externalid::text
            and not je._fivetran_deleted
            and not je.isreversal
            and je.reversaldate is NULL
    group by all
),
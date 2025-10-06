base as (
    with dle as (
        select
            id,
            netsuite_id,
            country
        from
            deel_treasury.deel_legal_entities
        where
            deletedat is null
    ),

    recon_records as (
        select
            sender_recon.id as externalid,
            sender_tx.amount,
            sender_acc.netsuiteaccountid as sendernetsuiteaccountid,
            sender_tx.currency,
            sender_tx.createdat as transactiondate,
            sender_acc.deellegalentityid,
            sender_tx.usdamount,
            sender_tx.providerrate as senderfxrate,
            receiver_recon.id as receiverreconciliationid,
            receiver_tx.amount as receiveramount,
            receiver_tx.usdamount as receiverusdamount,
            receiver_acc.netsuiteaccountid as receivernetsuiteaccountid,
            receiver_tx.currency as receivercurrency,
            receiver_tx.createdat as receivertxdate,
            coalesce(sender_tx.fee, 0) as senderfee,
            coalesce(receiver_tx.fee, 0) as receiverfee
        from
            deel_treasury.reconciliations as sender_recon
        inner join deel_treasury.financial_transactions as sender_tx
            on
                sender_recon.id = sender_tx.reconciliationid
                and sender_tx.deletedat is null
        inner join deel_treasury.financial_accounts as sender_acc
            on
                sender_tx.financialaccountid = sender_acc.id
                and sender_acc.deletedat is null
        inner join deel_treasury.reconciliations as receiver_recon
            on
                sender_recon.receiverid = receiver_recon.id
                and receiver_recon.deletedat is null
                and receiver_recon.isreconciled
        inner join deel_treasury.financial_transactions as receiver_tx
            on
                receiver_recon.id = receiver_tx.reconciliationid
                and receiver_tx.deletedat is null
                and sender_tx.currency = receiver_tx.currency
                and receiver_tx.financialaccountid <> 127
        inner join deel_treasury.financial_accounts as receiver_acc
            on
                receiver_tx.financialaccountid = receiver_acc.id
                and receiver_acc.deletedat is null
                and sender_acc.deellegalentityid
                = receiver_acc.deellegalentityid
        where
            sender_recon.isreconciled
            and sender_recon.deelplatformtype is null
            and sender_recon.type in ('Inter-Account', 'Inter-Company')
            and sender_recon.deletedat is null
            and sender_tx.financialaccountid <> receiver_tx.financialaccountid
            and sender_recon.id > 0
            and sender_tx.createdat = :daterange
            and sender_acc.netsuiteaccountid not in (
                2149,
                2859,
                5228,
                3481,
                2880,
                1172,
                327,
                2469,
                2468,
                2395,
                329,
                328,
                326,
                3480,
                5795,
                5798,
                3775,
                3780,
                3786,
                3788,
                3795,
                3798,
                3799,
                3806,
                3814,
                3823,
                3824
            )
            and receiver_acc.netsuiteaccountid not in (
                2149,
                2859,
                5228,
                3481,
                2880,
                1172,
                327,
                2469,
                2468,
                2395,
                329,
                328,
                326,
                3480,
                5795,
                5798,
                3775,
                3780,
                3786,
                3788,
                3795,
                3798,
                3799,
                3806,
                3814,
                3823,
                3824
            )
            and receiver_acc.id not in (127, 3108, 6192, 2285)
            and sender_acc.id not in (127, 3108, 6192, 2285)
        order by
            sender_recon.id asc
    )

    select recon_records.externalid as reconciliationid
    from
        recon_records
    inner join
        dle as sender_entity
        on recon_records.deellegalentityid = sender_entity.id
    where sender_entity.netsuite_id not in (166)
),

agg as (
    select
        'intra_company_funds_transfer' as event_type,
        iff(nt.id is not null, true, false) as is_migrated,
        count(*)
    from
        base
    left join netsuite2.transaction as nt
        on
            nt.custbodytms_reconciliation_id::text = base.reconciliationid::text
            and not nt.isreversal
            and not nt._fivetran_deleted
            and nt.reversaldate is null
    group by all
),
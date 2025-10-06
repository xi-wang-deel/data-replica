sender_inter_company as (
    select
        sender_r.id as externalid,
        sender_tx.amount,
        sender_tx.usdamount,
        sender_acc.netsuiteaccountid,
        sender_tx.currency,
        sender_tx.createdat as transactiondate,
        sender_dle.netsuite_id::text as subsidiaryid,
        sender_r.receiverid as receiver_id,
        COALESCE(sender_tx.fee, 0) as fee,
        COALESCE(sender_tx.providerfxratefee, 0) as providerfxratefee,
        COALESCE(sender_dle.country, 'US') as country
    from
        deel_treasury.financial_transactions as sender_tx
    inner join
        deel_treasury.reconciliations as sender_r
        on sender_tx.reconciliationid = sender_r.id
    inner join deel_treasury.reconciliations as receiver_r
        on
            sender_r.receiverid = receiver_r.id
            and receiver_r.isreconciled
            and receiver_r.deletedat is NULL
    inner join deel_treasury.financial_transactions as receiver_tx
        on
            receiver_r.id = receiver_tx.reconciliationid
            and receiver_tx.deletedat is NULL
    inner join deel_treasury.financial_accounts as sender_acc
        on
            sender_tx.financialaccountid = sender_acc.id
            and sender_acc.deletedat is NULL
    inner join deel_treasury.financial_accounts as receiver_acc
        on
            receiver_tx.financialaccountid = receiver_acc.id
            and receiver_acc.deletedat is NULL
    inner join deel_treasury.deel_legal_entities as receiver_dle
        on
            receiver_acc.deellegalentityid = receiver_dle.id
            and receiver_dle.deletedat is NULL
    inner join deel_treasury.deel_legal_entities as sender_dle
        on
            sender_acc.deellegalentityid = sender_dle.id
            and sender_dle.deletedat is NULL
            and receiver_dle.id != sender_dle.id
    where
        sender_r.isreconciled
        and sender_dle.id not in (578)
        and sender_r.type in ('Inter-Account', 'Inter-Company')
        and sender_r.deletedat is NULL
        and sender_r.deelplatformtype is NULL
        and sender_tx.deletedat is NULL
        and (
            sender_tx.createdat >= '2023-01-01'
            or (
                sender_tx.createdat >= '2022-01-01'
                and sender_dle.id = 743
            )
            or (
                sender_tx.createdat >= '2023-01-01'
                and sender_dle.id in (2, 54)
            )
        )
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
            5798
        )
        and sender_r.id > 0
        and sender_tx.createdat = :daterange
    order by
        sender_r.id asc
),

receiver_inter_company as (
    select
        r.id as externalid,
        tx.amount,
        tx.usdamount,
        acc.netsuiteaccountid,
        tx.currency,
        tx.createdat as transactiondate,
        dle.netsuite_id::text as subsidiaryid,
        COALESCE(tx.fee, 0) as fee,
        COALESCE(tx.providerfxratefee, 0) as providerfxratefee
    from
        deel_treasury.financial_transactions as tx
    inner join deel_treasury.reconciliations as r
        on
            tx.reconciliationid = r.id
            and r.deletedat is NULL
    inner join deel_treasury.financial_accounts as acc
        on
            tx.financialaccountid = acc.id
            and acc.deletedat is NULL
    inner join deel_treasury.deel_legal_entities as dle
        on
            acc.deellegalentityid = dle.id
            and dle.deletedat is NULL
    where
        r.id in (
            select receiver_id
            from
                sender_inter_company
        )
        and dle.id not in (578)
        and acc.netsuiteaccountid not in (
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
            5798
        )
),

inter_company_intermediate as (
    select
        sender.externalid as senderid,
        receiver.externalid as receiverid
    from
        sender_inter_company as sender
    inner join
        receiver_inter_company as receiver
        on sender.receiver_id = receiver.externalid
),

base as (
    select
        senderid as externalid,
        'sender' as type
    from
        inter_company_intermediate
    union all
    select
        receiverid as externalid,
        'receiver' as type
    from
        inter_company_intermediate
),

agg as (
    select
        lower(jt.name) as event_type,
        iff(je.id is not NULL, TRUE, FALSE) as is_migrated,
        COUNT(distinct base.externalid)

    from
        base
    inner join netsuite2.transaction as je
        on
            je.custbodytms_reconciliation_id::text
            = base.externalid::text
            and not je._fivetran_deleted
            and je.reversal is NULL
            and not je.isreversal
            and je.reversal is NULL
    inner join netsuite2.customlist93 as jt on je.custbody_deel_je_type = jt.id
    group by all
),
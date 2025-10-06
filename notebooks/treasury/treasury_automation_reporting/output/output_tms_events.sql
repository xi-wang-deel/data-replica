
                    with failed_intra_company_transfer as (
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

failed_intra_company_transfer_agg as (
    select
        'failed_intra_company_transfer' as event_type,
        IFF(je.id is not NULL, TRUE, FALSE) as is_migrated,
        COUNT(*)
    from
        failed_intra_company_transfer
    left join netsuite2.transaction as je
        on
            je.custbodytms_reconciliation_id::text = failed_intra_company_transfer.externalid::text
            and not je._fivetran_deleted
            and not je.isreversal
            and je.reversaldate is NULL
    group by all
),sender_inter_company as (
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

inter_company as (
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

inter_company_agg as (
    select
        lower(jt.name) as event_type,
        iff(je.id is not NULL, TRUE, FALSE) as is_migrated,
        COUNT(distinct inter_company.externalid)

    from
        inter_company
    inner join netsuite2.transaction as je
        on
            je.custbodytms_reconciliation_id::text
            = inter_company.externalid::text
            and not je._fivetran_deleted
            and je.reversal is NULL
            and not je.isreversal
            and je.reversal is NULL
    inner join netsuite2.customlist93 as jt on je.custbody_deel_je_type = jt.id
    group by all
),intra_company_intermediate as (
    with selected_sender as (
        select
            sender_r.id as sender_id,
            receiver_r.id as receiver_id
        from
            deel_treasury.reconciliations as sender_r
        inner join deel_treasury.financial_transactions as sender_tx
            on
                sender_r.id = sender_tx.reconciliationid
                and sender_tx.deletedat is null
        inner join deel_treasury.financial_accounts as sender_acc
            on
                sender_tx.financialaccountid = sender_acc.id
                and sender_acc.deletedat is null
        inner join deel_treasury.reconciliations as receiver_r
            on
                sender_r.receiverid = receiver_r.id
                and receiver_r.isreconciled
                and receiver_r.deletedat is null
        inner join deel_treasury.financial_transactions as receiver_tx
            on
                receiver_r.id = receiver_tx.reconciliationid
                and receiver_tx.deletedat is null
        inner join deel_treasury.financial_accounts as receiver_acc
            on
                receiver_tx.financialaccountid = receiver_acc.id
                and receiver_acc.deletedat is null
        inner join deel_treasury.deel_legal_entities as sender_entity
            on
                sender_acc.deellegalentityid = sender_entity.id
                and sender_entity.deletedat is null
        inner join deel_treasury.deel_legal_entities as receiver_entity
            on
                receiver_acc.deellegalentityid = receiver_entity.id
                and receiver_entity.deletedat is null
        where
            sender_r.isreconciled
            and sender_r.type in ('Inter-Account', 'Inter-Company')
            and sender_r.deletedat is null
            and sender_r.deelplatformtype is null
            and sender_tx.direction = 'OUTGOING'
            and sender_tx.currency != receiver_tx.currency
            and sender_entity.id = receiver_entity.id
            and sender_r.id > 0
            and sender_tx.createdat = :daterange
            and sender_tx.usdamount > 0.1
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
                5249,
                3790,
                5830,
                5828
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
                5249,
                3790,
                5830,
                5828
            )
        order by
            sender_r.id asc
    )

    select
        sender_r.id::text as sender_id,
        receiver_r.id::text as receiver_id
    from
        deel_treasury.reconciliations as sender_r
    inner join deel_treasury.financial_transactions as sender_tx
        on
            sender_r.id = sender_tx.reconciliationid
            and sender_tx.deletedat is null
    inner join deel_treasury.financial_accounts as sender_acc
        on
            sender_tx.financialaccountid = sender_acc.id
            and sender_acc.deletedat is null
    inner join deel_treasury.deel_legal_entities as sender_entity
        on
            sender_acc.deellegalentityid = sender_entity.id
            and sender_entity.deletedat is null
    inner join deel_treasury.reconciliations as receiver_r
        on
            sender_r.receiverid = receiver_r.id
            and receiver_r.deletedat is null
            and receiver_r.isreconciled
    inner join deel_treasury.financial_transactions as receiver_tx
        on
            receiver_r.id = receiver_tx.reconciliationid
            and receiver_tx.deletedat is null
    inner join deel_treasury.financial_accounts as receiver_acc
        on
            receiver_tx.financialaccountid = receiver_acc.id
            and receiver_acc.deletedat is null
    where
        exists (
            select 1
            from
                selected_sender
            where
                selected_sender.sender_id = sender_r.id
        )
        and sender_tx.currency != receiver_tx.currency
        and sender_r.deelplatformtype is null
        and receiver_r.deelplatformtype is null
    group by
        sender_r.id,
        receiver_r.id,
        sender_entity.netsuite_id,
        sender_entity.country,
        sender_r.id,
        sender_entity.netsuite_id,
        sender_entity.country
    order by
        sender_r.id asc
),

netsuite_data_intra_company_current_exchange as (
    select
        transaction.externalid,
        transaction.custbodytms_reconciliation_id
    from
        netsuite2.transaction
    where
        not _fivetran_deleted
        and custbody_deel_je_type is not null
        and externalid is not null
),

intra_company_currency_exchange as (
    select
        intra_company_intermediate.sender_id as external_id,
        'sender' as type
    from intra_company_intermediate
    union all
    select
        intra_company_intermediate.receiver_id as external_id,
        'receiver' as type
    from intra_company_intermediate
),

intra_company_currency_exchange_agg as (
    select
        'intra_company_currency_exchange' as event_type,
        iff(netsuite_data.externalid is not null, true, false) as is_migrated,
        count(intra_company_currency_exchange.external_id)

    from
        intra_company_currency_exchange
    left join
        netsuite_data_intra_company_current_exchange as netsuite_data
        on
            intra_company_currency_exchange.external_id
            = netsuite_data.custbodytms_reconciliation_id
    group by all
),
                    unioned as (
                        select 'tms_events' as event_category, * from failed_intra_company_transfer_agg union all select 'tms_events' as event_category, * from inter_company_agg union all select 'tms_events' as event_category, * from intra_company_currency_exchange_agg
                    )
                    select * from unioned
                    order by 1, 2
                
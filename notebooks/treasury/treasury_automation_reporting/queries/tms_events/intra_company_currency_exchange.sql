intra_company_intermediate as (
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

base as (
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

agg as (
    select
        'intra_company_currency_exchange' as event_type,
        iff(netsuite_data.externalid is not null, true, false) as is_migrated,
        count(base.external_id)

    from
        base
    left join
        netsuite_data_intra_company_current_exchange as netsuite_data
        on
            base.external_id
            = netsuite_data.custbodytms_reconciliation_id
    group by all
),
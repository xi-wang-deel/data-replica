base as (
    select sender_recon.id as externalid
    from deel_treasury.reconciliations as sender_recon
    inner join deel_treasury.reconciliations as receiver_recon
        on
            sender_recon.receiverid = receiver_recon.id
            and receiver_recon.deletedat is null
    inner join deel_treasury.financial_transactions as sender_tx
        on
            sender_recon.id = sender_tx.reconciliationid
            and sender_tx.deletedat is null
    inner join deel_treasury.financial_transactions as receiver_tx
        on
            receiver_recon.id = receiver_tx.reconciliationid
            and receiver_tx.deletedat is null
    inner join deel_treasury.financial_accounts as sender_account
        on
            sender_tx.financialaccountid = sender_account.id
            and sender_account.deletedat is null
    where
        receiver_tx.financialaccountid = 127
        and sender_recon.isreconciled
        and sender_recon.deletedat is null
        and receiver_recon.isreconciled
        and receiver_tx.description = 'Prefund'
        and sender_tx.CREATEDAT = :daterange
        and sender_recon.id > 0

    order by sender_recon.id asc
),

netsuite_data_nium_prefund as (
    select externalid
    from netsuite2.transaction
    where
        not _fivetran_deleted
        and externalid like '%NIUM_PREFUND%'
),

agg as (
    select
        'nium_prefund' as event_type,
        iff(base.externalid is not null, true, false) as is_migrated,
        count(base.externalid)

    from base
    left join
        netsuite_data_nium_prefund as netsuite_data
        on netsuite_data.externalid = concat('NIUM_PREFUND:', base.externalid)
    group by all
),

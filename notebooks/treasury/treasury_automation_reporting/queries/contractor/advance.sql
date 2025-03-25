base as (
    select
        t.id::text as externalid,
        t.amount as advanceamount,
        t.user_id::text as externalentityid,
        t.currency,
        t.created_at as transactiondate
    from transaction as t
    inner join profile as p on t.user_id = p.id
    where
        t.transaction_type = 'pay_in'
        and t.contract_id = -210
        and t.deleted_at is NULL
        and t.created_at = :daterange
),

netsuite_data_advance as (
    select externalid
    from netsuite2.transaction
    where
        not _fivetran_deleted
        and externalid like 'ADVANCE:%'
),

agg as (
    select
        'advance' as event_type,
        iff(netsuite_data.externalid is not null, true, false) as is_migrated,
        count(base.externalid)
    from base
    left join
        netsuite_data_advance as netsuite_data
        on netsuite_data.externalid = concat('ADVANCE:', base.externalid)
    group by all
),
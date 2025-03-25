base as (
    select tx.id::text as externalid
    from transaction as tx
    inner join profile as p on tx.user_id = p.id
    where
        tx.deleted_at is null
        and tx.transaction_type = 'pay_out'
        and tx.contract_id = -204
        and p.profile_type = 'contractor'
        and tx.id > 0
        and tx.created_at = :daterange
    order by tx.id asc
),

netsuite_early_payout_fee as (
    select externalid
    from netsuite2.transaction
    where not _fivetran_deleted and externalid like '%EARLY_PAYOUT_FEE%'
),

agg as (
    select
        'early_payout_fee' as event_type,
        iff(netsuite_data.externalid is not null, true, false) as is_migrated,
        count(*)

    from base
    left join
        netsuite_early_payout_fee as netsuite_data
        on
            netsuite_data.externalid = concat('EARLY_PAYOUT_FEE:', base.externalid)
    group by all
),

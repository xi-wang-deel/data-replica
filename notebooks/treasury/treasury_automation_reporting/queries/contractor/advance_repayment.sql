base as (
    select
        t.id as externalid,
        t.user_id::text as externalentityid,
        t.currency,
        t.created_at as transactiondate,
        ABS(t.amount) as advancerepaymentamount,
        ABS(fee.amount) as feeamount
    from
        deel_public.transaction as t
    left join deel_public.transaction as fee
        on
            t.repayment_id = fee.repayment_id
            and fee.contract_id = -209
            and fee.deleted_at is NULL
    inner join profile as p on t.user_id = p.id
    where
        t.transaction_type = 'pay_out'
        and t.contract_id = -210
        and t.deleted_at is NULL
        and t.id > 0
        and t.created_at = :daterange
        and not t._fivetran_deleted
        and ABS(t.amount) > 0
    order by
        t.id asc
),

agg as (
    select
        'advance_repayment' as event_type,
        IFF(je.id is not NULL, TRUE, FALSE) as is_migrated,
        COUNT(*)
    from
        base
    left join netsuite2.transaction as je
        on je.externalid = CONCAT(
            'ADVANCE_REPAYMENT:',
            base.externalid
        )
        and not je._fivetran_deleted
        and not je.isreversal
        and je.reversaldate is NULL
    group by all
),
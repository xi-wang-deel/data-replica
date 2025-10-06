base as (
    select
        tx.id as externalid,
        tx.currency,
        tx.amount,
        tx.created_at as transactiondate,
        p.id as externalentityid,
        tx.item_id,
        (
            select COUNT(*)
            from eors as e
            where e.userid = p.id and (e.isdeel or e.isaffiliate)
        ) as deelaffeor_count
    from transaction as tx
    inner join profile as p on tx.user_id = p.id
    where
        tx.deleted_at is null
        and tx.transaction_type = 'pay_in'
        and tx.contract_id > 0
        and tx.created_at > '2023-01-01'
        and p.profile_type = 'contractor'
        and tx.id > 0
        and tx.CREATED_AT = :daterange
        and deelaffeor_count = 0
        and not tx._fivetran_deleted
    order by tx.id asc
),

netsuite_data_invoice_paid_to_contractor as (
    select
        nt.id,
        nt.externalid,
        COALESCE(
            REGEXP_SUBSTR(
                nt.externalid, '^INVOICE_PAID_TO_CONTRACTOR:(.+)', 1, 1, 'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^INVOICE_PAID_TO_INTERNAL_CONTRACTOR:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid, '^INVOICE_PAID_TO_VENDOR:(.+)', 1, 1, 'e'
            )
        ) as transaction_id
    from netsuite2.transaction as nt
    inner join netsuite2.customlist93 as jt on nt.custbody_deel_je_type = jt.id
    where
        not nt._fivetran_deleted
        and nt.createddate >= '2024-01-01'
        and jt.name in (
            'INVOICE_PAID_TO_INTERNAL_CONTRACTOR',
            'Invoice Paid to Contractor',
            'INVOICE_PAID_TO_VENDOR'
        )
),

agg as (
    select
        'invoice_paid_to_contractor' as event_type,
        iff(netsuite_data.id is null, true, false) as is_migrated,
        count(*)

    from base
    left join
        netsuite_data_invoice_paid_to_contractor as netsuite_data
        on base.externalid = netsuite_data.transaction_id
    group by all
),

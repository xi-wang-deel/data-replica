base as (
    with candidate_transactions as (
        select
            ft.id as "externalId",
            r.id as reconciliation_id
        from
            deel_treasury.financial_transactions as ft
        inner join deel_treasury.reconciliations as r
            on
                ft.reconciliationid = r.id
                and r.deelplatformtype in (
                    'Invoice', 'InvoicePaymentTransaction'
                )
                and r.deelplatformid is not NULL
                and r.deletedat is NULL
        where
            ft.deletedat is NULL

            and ft.id > 0
            AND ft.createdat = :daterange

        order by ft.id asc
    ),

    ranked_transactions as (
        select
            ct.*,
            ft.id as temp_transaction_id,
            ROW_NUMBER()
                over (
                    partition by ct."externalId"
                    order by ft.createdat desc, ft.id desc
                )
                as rnk
        from
            candidate_transactions as ct
        inner join
            deel_treasury.financial_transactions as ft
            on ct.reconciliation_id = ft.reconciliationid
    ),

    target_transactions as (
        select rt.* from
            ranked_transactions as rt
        where rt.temp_transaction_id = rt."externalId"
    ),

    target_transactions_with_data as (
        select
            ft.id as "externalId",
            ft.reconciliationid as "reconciliationId"
        from
            target_transactions as tt
        inner join
            deel_treasury.financial_transactions as ft
            on tt."externalId" = ft.id and ft.deletedat is NULL
        inner join
            deel_treasury.financial_accounts as fa
            on ft.financialaccountid = fa.id and fa.deletedat is NULL
        inner join
            deel_treasury.deel_legal_entities as dle
            on fa.deellegalentityid = dle.id and dle.deletedat is NULL
        left join deel_treasury.reconciliations as senderr
            on
                ft.reconciliationid = senderr.receiverid
                and senderr.deletedat is NULL
                and senderr.isreconciled
        left join deel_treasury.financial_transactions
            as senderft on senderr.id = senderft.reconciliationid
        and senderft.deletedat is NULL
        and senderft.direction = 'INCOMING'
    ),

    target_transactions_with_receipts as (
        select
            ttd.*,
            receipt.id as "receiptId"
        from target_transactions_with_data as ttd
        inner join deel_treasury.reconciliations as r
            on
                ttd."reconciliationId" = r.id
                and r.deelplatformtype = 'Invoice'
                and r.deletedat is NULL
        inner join invoice as receipt
            on
                r.deelplatformid = receipt.id
                and receipt.deleted_at is NULL
                and receipt.root_invoice_id is NULL
        union
        select
            ttd.*,
            receipt.id as "receiptId"
        from target_transactions_with_data as ttd
        inner join deel_treasury.reconciliations as r
            on
                ttd."reconciliationId" = r.id
                and r.deelplatformtype = 'InvoicePaymentTransaction'
                and r.deletedat is NULL
        inner join
            invoice_payments_transactions as ipt
            on r.deelplatformid = ipt.payments_transaction_id
        inner join invoice
            as receipt on ipt.invoice_id = receipt.id
        and receipt.deleted_at is NULL
        and receipt.root_invoice_id is NULL
    )

    select ttd."externalId" as externalid
    from target_transactions_with_data as ttd
),

netsuite_data_client_payment as (
    select
        nt.*,
        custbodytms_fin_tran_id as fin_tran_id,
        COALESCE(
            REGEXP_SUBSTR(nt.externalid, '^CLIENT_PAYMENT:(.+)', 1, 1, 'e'),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_IC_PARENT:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_IC_PARENT_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_IC_SUBSIDIARY:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_IC_SUBSIDIARY_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^LOCAL_CLIENT_PAYMENT:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^LOCAL_CLIENT_PAYMENT_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_IC_COLLECTION_FEE:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_IC_COLLECTION_FEE_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_IC_PARENT_FEE_RECOGNITION:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_IC_PARENT_FEE_RECOGNITION_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_IC_COLLECTOR:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_IC_COLLECTOR_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_IC_ISSUER:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_IC_ISSUER_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^LOCAL_CLIENT_PAYMENT_BY_INVOICE:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^LOCAL_CLIENT_PAYMENT_BY_INVOICE_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_IC_COLLECTION_FEE:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_IC_COLLECTION_FEE_FAILED:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_IC_PARENT_FEE_RECOGNITION:(.+)',
                1,
                1,
                'e'
            ),
            REGEXP_SUBSTR(
                nt.externalid,
                '^CLIENT_PAYMENT_BY_INVOICE_IC_PARENT_FEE_RECOGNITION_FAILED:(.+)',
                1,
                1,
                'e'
            )
        ) as check_fin_tran_id
    from
        netsuite2.transaction as nt
    where
        not nt._fivetran_deleted
        and nt.reversal is NULL
        and check_fin_tran_id is not NULL
),

agg as (
    select
        'client_payment' as event_type,
        IFF(netsuite_data_client_payment.id is not NULL, TRUE, FALSE)
            as is_migrated,
        COUNT(distinct base.externalid)
    from base
    left join
        netsuite_data_client_payment
        on netsuite_data_client_payment.fin_tran_id = base.externalid::text
    group by all
),
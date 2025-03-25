base AS (
    SELECT
        i.id AS externalid,
        fbt.organization_id AS externalentityid,
        fbt.amount,
        i.currency,
        fbt.created_at AS transactiondate
    FROM
        deel_public.fee_balance_transactions AS fbt
    INNER JOIN deel_public.invoice AS i ON fbt.invoice_id = i.id
    WHERE
        fbt.type = 'FEE_CREDIT'
        AND i.status IN ('paid', 'pending', 'processing')
        AND fbt.amount <> 0
        AND cancelled_at IS NULL
        AND fbt.created_at =:daterange
),

agg AS (
    SELECT
        'billing_coupon_credited' AS event_type,
        iff(nt.externalid IS NOT NULL, TRUE, FALSE) AS is_migrated,
        count(*)
    FROM
        base
    LEFT JOIN
        netsuite2.transaction
            AS nt
        ON
            nt.externalid = ('BILLING_CREDIT_COUPON_CREDITED:' || base.externalid)
            AND NOT nt._fivetran_deleted
            AND NOT nt.isreversal
            AND nt.reversaldate IS NULL
    group by all
),

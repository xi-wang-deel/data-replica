base AS (
    SELECT fbt.id AS externalid
    FROM
        deel_public.fee_balance_transactions AS fbt
    WHERE
        fbt.type = 'DEEL_CREDIT_FUNDING'
        AND canceled_at IS NULL
        AND fbt.created_at = :daterange
    ORDER BY
        fbt.id ASC
),

agg AS (
    SELECT
        'billing_coupon_credit_allocated' AS event_type,
        iff(nt.externalid IS NOT NULL, TRUE, FALSE) AS is_migrated,
        count(*)

    FROM
        base
    INNER JOIN netsuite2.transaction AS nt
        ON
            nt.externalid = ('BILLING_CREDIT_COUPON_ALLOCATED:' || base.externalid)
            AND NOT nt._fivetran_deleted
            AND NOT nt.isreversal
            AND nt.reversaldate IS NULL
    GROUP BY ALL
),

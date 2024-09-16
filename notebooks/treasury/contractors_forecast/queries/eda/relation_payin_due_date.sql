WITH load_payment_cycle AS (
    SELECT
        due_at,
        DATE_TRUNC('day', due_at) AS due_date,
        payment_cycle_id,
        contract_id
        
    FROM transformation.deel_public.stg_deel_public__payment_cycle
    WHERE due_at BETWEEN '2024-01-01' AND CURRENT_DATE()        
),
load_payin AS (
    SELECT 
        contract_id,
        transaction_id,
        profile_id,
        transaction_type,
        transaction_currency,
        transaction_subtype,
        amount_usd,
        cumulative_sum_amount_usd,
        created_at
    
    FROM analytics.dbt_finance.contractor_balances
    WHERE 1=1 
    -- AND contract_id = 314771
        AND created_at >= '2024-01-01'
        AND transaction_type = 'pay_in'
),
payin_and_payment_cycle AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY load_payment_cycle.contract_id, load_payment_cycle.payment_cycle_id ORDER BY ABS(TIMESTAMPDIFF(SECOND, load_payin.created_at, load_payment_cycle.due_at))) AS rn

    FROM load_payment_cycle
    LEFT JOIN load_payin USING(contract_id)
),
closest_records AS (
    SELECT
        due_at,
        created_at,
        DATEDIFF('day', due_at, created_at) AS number_days_between_due_and_payin,
        *

    FROM payin_and_payment_cycle WHERE rn = 1
)
SELECT
    -- IFF(number_days_between_due_and_payin >= -5 AND  number_days_between_due_and_payin <= 0, True, False),
    -- IFF(number_days_between_due_and_payin = -1, True, False),
    number_days_between_due_and_payin,
    COUNT(*)
FROM closest_records
WHERE number_days_between_due_and_payin BETWEEN -30 AND 30
GROUP BY 1;
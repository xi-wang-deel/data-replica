SET start_date = '2023-01-01';

WITH load_contractor_balances AS (
    SELECT     
        transaction_id,
        created_at
    
    FROM analytics.dbt_finance.contractor_balances
    WHERE 1=1 
        AND created_at >= $start_date
),
load_withdrawals AS (
    SELECT
        transaction_id,
        tms_financial_account_id,
        initial_withdrawal_amount_usd
        
    FROM analytics.dbt_finance.contractor_withdrawals_fintech_margin
    WHERE 1=1
        AND is_deel_card = FALSE
        AND tms_transaction_date >= $start_date
),
load_contractor_balances_with_withdrawals_financial_account AS (
    SELECT
        *
    FROM load_withdrawals
    LEFT JOIN load_contractor_balances USING(transaction_id)
)
SELECT
    DISTINCT
    tms_financial_account_id,
    TO_DATE(DATE_TRUNC('day', created_at))  AS payout_date,
    TO_DATE(DATE_TRUNC('month', created_at))  AS payout_month,
    SUM(initial_withdrawal_amount_usd)      AS total_withdrawal_amount
    
FROM load_contractor_balances_with_withdrawals_financial_account
GROUP BY ALL
SET start_date = '2023-01-01';
SET end_date = '2024-07-01';

CREATE TABLE IF NOT EXISTS sand_antoninj_transformation.public.test_table AS WITH load_contractor_balances AS (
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
        AND created_at BETWEEN $start_date AND $end_date
        
),
load_withdrawals AS (
    SELECT
        transaction_id,
        tms_financial_account_id
        
    FROM analytics.dbt_finance.contractor_withdrawals_fintech_margin
    WHERE 1=1
        AND tms_transaction_date BETWEEN $start_date AND $end_date
),
load_contractor_balances_with_withdrawals_financial_account AS (
    SELECT
        *
    FROM load_contractor_balances
    LEFT JOIN load_withdrawals USING(transaction_id)
),
load_contracts AS (
    SELECT
        contract_id,
        contract_type,
        contract_type_group,
        contract_type_main,
        payment_cycle_scale,
        compensation_scale
        
    FROM ANALYTICS.DBT_CONTRACTS.dim_contracts 
    WHERE 1=1
        AND contract_type_group IN ('fixed', 'payg', 'milestone')
),
balance_suroundings_pay_out AS (
    SELECT
        *,
        LAG(tms_financial_account_id) IGNORE NULLS OVER (PARTITION BY profile_id ORDER BY created_at)    AS previous_payout_financial_account,
        LEAD(tms_financial_account_id) IGNORE NULLS OVER (PARTITION BY profile_id ORDER BY created_at)   AS next_payout_financial_account
        
     FROM load_contractor_balances_with_withdrawals_financial_account
)
SELECT
    *
FROM balance_suroundings_pay_out
LEFT JOIN load_contracts USING(contract_id)
WHERE 1=1
    AND transaction_type = 'pay_in'
;
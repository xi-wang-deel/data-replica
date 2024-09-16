------------------------
-- QUERIES PARAMETERS --
------------------------

SET start_date = '2023-01-01';
SET end_date = '2024-07-01';
SET jpmorgan_start_date = '2023-11-01';


--------------
-- ANALYSIS --
--------------

-- IDENTIFY RELATION CONTRACTORS & PAYMENT METHOD -- 
-- First question: In 2024, what is the number different number of payment methods used per contractors ?
WITH load_contractor_withdrawals AS (
    SELECT
        *
    FROM analytics.dbt_finance.contractor_withdrawals_fintech_margin 
    WHERE 1=1
        AND tms_transaction_date BETWEEN $start_date AND $end_date
        AND is_deel_card = FALSE
),
count_number_payment_method AS (
    SELECT
        contractor_profile_id,
        COUNT(DISTINCT withdrawal_custom_payment_method) AS count_payment_method
        
    FROM load_contractor_withdrawals
    GROUP BY contractor_profile_id
),
count_contractor_per_number_payment_method AS (
    SELECT
        count_payment_method,
        COUNT(DISTINCT contractor_profile_id)  AS count_contractor_per_count_payment_method
        
    FROM count_number_payment_method
    GROUP BY count_payment_method
)
SELECT
  count_payment_method,
  count_contractor_per_count_payment_method,
  SUM(count_contractor_per_count_payment_method) OVER () AS count_total_contractor,
  (count_contractor_per_count_payment_method / count_total_contractor) AS percentage_contractors_per_count_payment_method_bucket
  
FROM count_contractor_per_number_payment_method
ORDER BY count_payment_method DESC;
-- 80% of the contractors have 1 withdrawal payment method



-- IDENTIFY RELATION CONTRACTORS & FINANCIAL ACCOUNT -- 
-- Next question: What is the percentage that are only comming from the same financial account in Deel? 
WITH load_contractor_withdrawals AS (
    SELECT
        *
    FROM analytics.dbt_finance.contractor_withdrawals_fintech_margin 
    WHERE 1=1
        AND tms_transaction_date BETWEEN $start_date AND $end_date
        AND is_deel_card = FALSE
),
count_number_financial_account AS (
    SELECT
        contractor_profile_id,
        COUNT(DISTINCT tms_financial_account_id) AS count_financial_account
        
    FROM load_contractor_withdrawals
    GROUP BY contractor_profile_id
),
count_contractor_per_number_financial_account AS (
    SELECT
        count_financial_account,
        COUNT(DISTINCT contractor_profile_id)  AS count_contractor_per_count_financial_account
        
    FROM count_number_financial_account
    GROUP BY count_financial_account
)
SELECT
  count_financial_account,
  count_contractor_per_count_financial_account,
  SUM(count_contractor_per_count_financial_account) OVER () AS count_total_contractor,
  (count_contractor_per_count_financial_account / count_total_contractor) AS percentage_contractors_per_count_financial_account_bucket
  
FROM count_contractor_per_number_financial_account
ORDER BY count_financial_account DESC;
-- 76% are always doing transactions trough the same financial account. & 17% trought 2 financial account, vs 14% trough 2 payment methods.




-- FINANCIAL ACCOUNT BREAKDOWN -- 
-- Next question: For each of the financial account, what is the variation of amount withdrawn MoM ? 
    -- a) What are the biggest financial account in Deel ? 
WITH load_contractor_withdrawals AS (
    SELECT
        *
    FROM analytics.dbt_finance.contractor_withdrawals_fintech_margin 
    WHERE 1=1
        AND tms_transaction_date BETWEEN $start_date AND $end_date
        AND is_deel_card = FALSE
)
SELECT
    DISTINCT
    tms_financial_account_id,
    SUM(initial_withdrawal_amount_usd) OVER (PARTITION BY tms_financial_account_id) AS total_withdrawal_amount_per_account,
    SUM(initial_withdrawal_amount_usd) OVER ()                                      AS total_withdrawal_amount,
    total_withdrawal_amount_per_account / total_withdrawal_amount                   AS percentage_withdrawal_amount_per_account
FROM load_contractor_withdrawals
ORDER BY total_withdrawal_amount_per_account DESC;
    -- 75% of the withdrawed money is comming from 4 accounts in Deel.
       -- acc 2319: USD, jpmorgan
       -- acc 94: USD, dlocal
       -- acc 19: EUR, wise
       -- acc 15 USD, wise

       
    -- b) If we focus on these 4 financial accounts, what is the variability we're observing ?
WITH load_contractor_withdrawals AS (
    SELECT
        *
    FROM analytics.dbt_finance.contractor_withdrawals_fintech_margin 
    WHERE 1=1
        AND ((tms_transaction_date BETWEEN $start_date AND $end_date AND tms_financial_account_id IN (94, 19, 15))
        OR (tms_transaction_date BETWEEN $jpmorgan_start_date AND $end_date AND tms_financial_account_id IN (2319)))
        AND is_deel_card = FALSE
),
monthly_withdrawal_amount_per_financial_account AS (
    SELECT
        tms_financial_account_id,
        DATE_TRUNC('month', tms_transaction_date)   AS tms_transaction_month,
        SUM(initial_withdrawal_amount_usd)          AS monthly_withdrawal_amount
        
    FROM load_contractor_withdrawals
    GROUP BY tms_financial_account_id, tms_transaction_month

)
SELECT
    tms_financial_account_id, 
    tms_transaction_month,
    monthly_withdrawal_amount,
    LAG(monthly_withdrawal_amount) OVER (PARTITION BY tms_financial_account_id ORDER BY tms_transaction_month) AS previous_month_withdrawal_amount,
    (1 - (previous_month_withdrawal_amount / monthly_withdrawal_amount)) AS mom_relative_withdrawal_amount_change,
    monthly_withdrawal_amount - previous_month_withdrawal_amount AS mom_absolute_usd_withdrawal_amount_change
    
FROM monthly_withdrawal_amount_per_financial_account
ORDER BY tms_financial_account_id, tms_transaction_month;
    -- Variation is never higher and lower than 20% expect.
        -- We observe a constant increase in December.

    -- c) If we look at a daily basis, what is the variability we're observing ? 
WITH load_contractor_withdrawals AS (
    SELECT
        *
    FROM analytics.dbt_finance.contractor_withdrawals_fintech_margin 
    WHERE 1=1
        AND ((tms_transaction_date BETWEEN $start_date AND $end_date AND tms_financial_account_id IN (94, 19, 15))
        OR (tms_transaction_date BETWEEN $jpmorgan_start_date AND $end_date AND tms_financial_account_id IN (2319)))
        AND is_deel_card = FALSE
),
monthly_withdrawal_amount_per_financial_account AS (
    SELECT
        tms_financial_account_id,
        DATE_TRUNC('day', tms_transaction_date)   AS tms_transaction_day,
        SUM(initial_withdrawal_amount_usd)          AS monthly_withdrawal_amount
        
    FROM load_contractor_withdrawals
    GROUP BY tms_financial_account_id, tms_transaction_day

)
SELECT
    tms_financial_account_id, 
    tms_transaction_day,
    monthly_withdrawal_amount,
    LAG(monthly_withdrawal_amount) OVER (PARTITION BY tms_financial_account_id ORDER BY tms_transaction_day) AS previous_month_withdrawal_amount,
    (1 - (previous_month_withdrawal_amount / monthly_withdrawal_amount)) AS mom_relative_withdrawal_amount_change,
    monthly_withdrawal_amount - previous_month_withdrawal_amount AS mom_absolute_usd_withdrawal_amount_change
    
FROM monthly_withdrawal_amount_per_financial_account
WHERE 1=1
ORDER BY tms_financial_account_id, tms_transaction_day;
    -- We can observe a strong seasonality

-- Question: How many withdrawals contractors have on a monthly basis
WITH load_contractor_withdrawals AS (
    SELECT
        *
    FROM analytics.dbt_finance.contractor_withdrawals_fintech_margin 
    WHERE 1=1
        AND ((tms_transaction_date BETWEEN $start_date AND $end_date AND tms_financial_account_id IN (94, 19, 15))
        OR (tms_transaction_date BETWEEN $jpmorgan_start_date AND $end_date AND tms_financial_account_id IN (2319)))
        AND is_deel_card = FALSE
),
count_transaction_per_contractor_per_month AS (SELECT
    contractor_profile_id,
    DATE_TRUNC('month', tms_transaction_date) AS transaction_month,
    COUNT(*)                                  AS count_transaction
    
FROM load_contractor_withdrawals
GROUP BY contractor_profile_id, transaction_month)
SELECT
    count_transaction,
    transaction_month,
    COUNT(DISTINCT contractor_profile_id) AS count_contractors

FROM count_transaction_per_contractor_per_month
WHERE transaction_month = '2024-05-01'
GROUP BY count_transaction, transaction_month;
-- Very skewed distribution, most of the contractors are doing 1 or 2 transactions a month.

-- Question: For the one doing one transaction a month, at what moment of the month are they doing it ?
-- Could we identify the amount of these customers and assume that it'll stay the same ?
WITH load_contractor_withdrawals AS (
    SELECT
        *
    FROM analytics.dbt_finance.contractor_withdrawals_fintech_margin 
    WHERE 1=1
        AND ((tms_transaction_date BETWEEN $start_date AND $end_date AND tms_financial_account_id IN (94, 19, 15))
        OR (tms_transaction_date BETWEEN $jpmorgan_start_date AND $end_date AND tms_financial_account_id IN (2319)))
        AND is_deel_card = FALSE
),
contractor_with_one_transaction AS (SELECT
    contractor_profile_id,
    DATE_TRUNC('month', tms_transaction_date) AS transaction_month,
    COUNT(*)                                  AS count_transaction
    
FROM load_contractor_withdrawals
WHERE transaction_month = '2024-05-01'
GROUP BY contractor_profile_id, transaction_month
HAVING count_transaction = 1)
SELECT 
    DATE_TRUNC('day', tms_transaction_date) AS transaction_day,
    COUNT(DISTINCT load_contractor_withdrawals.contractor_profile_id) AS count_contracotrs
    
FROM contractor_with_one_transaction
LEFT JOIN load_contractor_withdrawals ON load_contractor_withdrawals.contractor_profile_id=contractor_with_one_transaction.contractor_profile_id AND load_contractor_withdrawals.tms_transaction_date BETWEEN '2024-06-01' AND '2024-07-01'
GROUP BY transaction_day;
-- We can observe quite a constant periodicity with a spike in the end of the month and in the first week as well. The week before the end of the month tend to be with less transactions until the spike.

-- Question: How many contractors have auto-withdrawals ? Would it be possible to forecast them ? 
WITH load_contractor_withdrawals AS (
    SELECT
        *
    FROM analytics.dbt_finance.contractor_withdrawals_fintech_margin 
    WHERE 1=1
        AND ((tms_transaction_date BETWEEN $start_date AND $end_date AND tms_financial_account_id IN (94, 19, 15))
        OR (tms_transaction_date BETWEEN $jpmorgan_start_date AND $end_date AND tms_financial_account_id IN (2319)))
        AND is_deel_card = FALSE        
),
load_profile AS (
    SELECT
        profile_id,
        is_auto_withdraw_enabled
        
    FROM transformation.deel_public.stg_deel_public__profile
)
SELECT
    is_auto_withdraw_enabled,
    DATE_TRUNC('month', tms_transaction_date) AS tms_transaction_month,
    COUNT(DISTINCT contractor_profile_id) AS count_contractor
    
FROM load_contractor_withdrawals
LEFT JOIN load_profile ON load_profile.profile_id=load_contractor_withdrawals.contractor_profile_id
GROUP BY is_auto_withdraw_enabled, tms_transaction_month
;
-- 35% of contractors have autowithdrawal activated

----------------------
--- CONTRACTS TYPE ---
----------------------


-- Question: For the current active contracts that we have, are we having a payment due date ? 
SELECT 
    contract_type_group,
    IFF(next_payment_due_at IS NOT NULL, True, False) AS contract_with_payment_due_date,
    COUNT(DISTINCT contract_id)
    
FROM ANALYTICS.DBT_CONTRACTS.DIM_CONTRACTS 
WHERE 1=1
    AND contract_type_group IN ('fixed', 'payg', 'milestone')
    AND is_active_now = True
GROUP BY contract_type_group, contract_with_payment_due_date;
-- For fixed and payg we have a vast majority of payment due date.

-- Question: When are the payment due date during the next period ? 
SELECT 
    DATE_TRUNC('day', next_payment_due_at) AS payment_due_date,
    COUNT(DISTINCT contract_id)
    
FROM ANALYTICS.DBT_CONTRACTS.DIM_CONTRACTS 
WHERE 1=1
    AND contract_type_group IN ('fixed', 'payg', 'milestone')
    AND is_active_now = True
    AND next_payment_due_at BETWEEN CURRENT_DATE AND '2025-01-01'

GROUP BY payment_due_date;
-- Most of them happen to be in the end of the month, during the first week and on the 15 & 22

-- Question: How long is the money staying on the balance of the client ? 
-- When a given amount of money is entering on a bank account, what is the probablility that it's going away in the next day, in the 2 days...
WITH contractor_balances AS (
    SELECT 
        DATE_TRUNC('day', created_at) AS created_day,
        * 

    FROM ANALYTICS.DBT_FINANCE.CONTRACTOR_BALANCES
    WHERE 1=1 
        AND created_at BETWEEN '2024-01-01' AND '2024-06-01'
),
daily_movements AS (
    SELECT
        created_day,
        profile_id,
        transaction_type,
        SUM(amount_usd) AS amount_usd
            
    FROM contractor_balances
    GROUP BY created_day, profile_id, transaction_type
)
SELECT
    created_day,
    profile_id,
    transaction_type,
    amount_usd,
    LAG(created_day) OVER (PARTITION BY profile_id ORDER BY created_day, transaction_type)      AS previous_transaction_date,
    DATEDIFF(day, previous_transaction_date, created_day)                                       AS previous_transaction_number_days,
    LAG(amount_usd) OVER (PARTITION BY profile_id ORDER BY created_day, transaction_type)       AS previous_transaction_amount,
    LAG(transaction_type) OVER (PARTITION BY profile_id ORDER BY created_day, transaction_type) AS previous_transaction_type
    
FROM daily_movements;
-- IMPORTANT: Using Python, we can see that most of the pay-out happen in the next day and 100% of the amount is withdrawn.

-- Question: Are the forecasted amount reliable ? If we compare the next forecasted payment with the actual payment, how different it is ? 
SELECT
    IFF(next_payment_due_at IS NOT NULL, True, False) AS as_payment_due_date,
    COUNT(DISTINCT contract_id)
FROM analytics.dbt_contracts.dim_contracts
WHERE 1=1
    AND is_active_now = True
    AND contract_type_group IN ('fixed', 'payg')
GROUP BY as_payment_due_date;
-- There is no relialbe way to compute the expected payment amount. The only way is to use past months payment.
-- So the solution of using forecasted payment might not be reliable as we would rely on past data, as an ARIMA will do.
-- It would be interesting to compare this technic with an ARIMA.

-- Connect payment cycle with contracts
WITH load_contracts AS (
    SELECT
        *
    FROM analytics.dbt_contracts.dim_contracts
    WHERE 1=1
        AND contract_type_group IN ('fixed', 'payg')
),
load_payment_cycle AS (
    SELECT 
        * 
    FROM TRANSFORMATION.DEEL_PUBLIC.STG_DEEL_PUBLIC__PAYMENT_CYCLE
    WHERE created_at BETWEEN '2024-04-01' AND '2024-06-01'
)
SELECT
    DATE_TRUNC('day', due_at) AS due_date,
    COUNT(*)
    
FROM load_payment_cycle
LEFT JOIN load_contracts USING(contract_id)
WHERE due_date BETWEEN '2024-04-01' AND '2024-07-01'
GROUP BY due_date;
-- Are all pay-in in this table ?
-- What is the amount that we are able to track from this table ?


-- Is it possible to break down in different payment cycle to provide to the ARIMA ? 
WITH load_contractor_balances AS (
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
    AND transaction_type = 'pay_in';
-- Using python we can identify a clear periodicity Clear periodicity


-- Is it possible to determine which is the pay-out associated to a given acount ? 
-- I would need to perform a matching from the pay-in to the financial account that I estimate would be used ?
-- Pour chaque client, pour une date precise, quelle est le dernier compte qu'il a utiliser, utiliser le meme pour le prochain pay-in 
SELECT
    *
FROM analytics.dbt_finance.contractor_balances
WHERE transaction_id = 34449601;

SELECT
    *
FROM analytics.dbt_payments.fact_transactions
WHERE transaction_id = 35069899
LIMIT 10;


SELECT
    *
FROM analytics.dbt_treasury.fact_treasury_transactions
LIMIT 10;
-- transaction_id: 35069899, ZAR, 311.78

select 
    ft.financial_account_id, 
    bal.*
from analytics.dbt_finance.contractor_balances as bal
left join transformation.deel_treasury.STG_DEEL_TREASURY__FINANCIAL_TRANSACTIONS as ft on bal.transaction_id = ft.financial_transaction_id
WHERE 1=1
    AND transaction_id = 34449601
    AND bal.created_at BETWEEN $start_date AND $end_date;

-- Question: If we plot the pay-in and pay-out in a day, how does it looks like ? 
WITH load_contractor_balances AS (
    SELECT 
        contract_id,
        transaction_id,
        profile_id, 
        transaction_type,
        transaction_currency,
        transaction_subtype,
        amount_usd,
        cumulative_sum_amount_usd,
        created_at,
    
    FROM analytics.dbt_finance.contractor_balances
    WHERE 1=1 
        AND created_at BETWEEN $start_date AND $end_date
)
SELECT
    DATE_TRUNC('day', created_at)       AS created_day,
    transaction_type,
    SUM(ABS(amount_usd))                AS transacted_amount
    
FROM load_contractor_balances
GROUP BY created_day, transaction_type;


WITH load_contractor_balances AS (
    SELECT 
        contract_id,
        transaction_id,
        profile_id, 
        transaction_type,
        transaction_currency,
        transaction_subtype,
        amount_usd,
        cumulative_sum_amount_usd,
        created_at,
        is_eod_balance
    
    FROM analytics.dbt_finance.contractor_balances
    WHERE 1=1 
        AND created_at BETWEEN $start_date AND $end_date
)
SELECT
    DATE_TRUNC('day', created_at)       AS created_day,    
    cumulative_sum_amount_usd / 1000 * 1000 AS bucket_amout
    
FROM load_contractor_balances
WHERE is_eod_balance = True 
    AND created_day = '2024-05-10';

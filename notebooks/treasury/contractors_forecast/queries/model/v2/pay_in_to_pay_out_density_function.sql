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
        AND created_at >= '2024-01-01'
        AND transaction_type = 'pay_out'
),
load_payin_table AS (
    SELECT
        previous_payout_financial_account,
        profile_id,
        MIN(created_at) AS created_at,
        SUM(amount_usd) AS amount_usd
    FROM sand_antoninj_transformation.public.test_table
    WHERE 1=1
        AND created_at BETWEEN '2024-01-01' AND '2024-06-01'
    GROUP BY previous_payout_financial_account, profile_id
),
payin_and_payout_with_row_number AS (
    SELECT
        load_payin_table.created_at                                                         AS pay_in_date, 
        DATE_TRUNC('day', load_contractor_balances.created_at)                              AS created_date_payout,
        ABS(load_contractor_balances.amount_usd)                                            AS payout_amount_usd,
        DATEDIFF('hour', load_payin_table.created_at, load_contractor_balances.created_at)  AS diff_hour_payin_to_payout,
        CAST(diff_hour_payin_to_payout / 24 AS INT)                                         AS diff_day_to_payout,
        ROW_NUMBER() OVER (PARTITION BY profile_id ORDER BY diff_hour_payin_to_payout)      AS rn,
        *
        
    FROM load_payin_table
    LEFT JOIN load_contractor_balances USING(profile_id)
    WHERE diff_hour_payin_to_payout >= 0
),
grouped_data AS (
    SELECT DISTINCT
        previous_payout_financial_account,
        diff_day_to_payout,
        SUM(payout_amount_usd) OVER (PARTITION BY diff_day_to_payout, previous_payout_financial_account) AS payout_per_day,
        SUM(payout_amount_usd) OVER (PARTITION BY previous_payout_financial_account)                     AS total_payout
        
    FROM payin_and_payout_with_row_number
    WHERE rn = 1
)
SELECT
    *,
    payout_per_day / total_payout AS ratio_payout_per_day
    
FROM grouped_data
ORDER BY diff_day_to_payout DESC
;
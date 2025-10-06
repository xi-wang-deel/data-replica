SET start_date = '2023-11-01';

DROP TABLE IF EXISTS  sand_antoninj_transformation.public.contractor_withdrawal_forecast_payin_to_payout_function;
CREATE TABLE IF NOT EXISTS sand_antoninj_transformation.public.contractor_withdrawal_forecast_payin_to_payout_function AS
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
        created_at AS created_at_payout

    FROM analytics.dbt_finance.contractor_balances
    WHERE 1=1
        AND created_at >= $start_date
        AND transaction_type = 'pay_out'
),
load_withdrawals AS (
    SELECT
        transaction_id,
        tms_financial_account_id,
        tms_transaction_date

    FROM analytics.dbt_finance.contractor_withdrawals_fintech_margin
    WHERE 1=1
        AND tms_transaction_date >= $start_date
),
load_contractor_balances_with_withdrawals_financial_account AS (
    SELECT
        *
    FROM load_contractor_balances
    LEFT JOIN load_withdrawals USING(transaction_id)
),
load_payin_table AS (
    SELECT
        previous_payout_financial_account,
        profile_id,
        MIN(created_at) AS created_at,
        SUM(amount_usd) AS amount_usd
    FROM sand_antoninj_transformation.public.contractor_withdrawal_forecast_payin
    WHERE 1=1
        AND created_at BETWEEN $start_date AND DATEADD('month', 3, $start_date)
    GROUP BY previous_payout_financial_account, profile_id
),
payin_and_payout_with_row_number AS (
    SELECT
        load_payin_table.created_at                                                         AS pay_in_date,
        DAYOFWEEK(load_payin_table.created_at)                                              AS pay_in_week_day,
        DATE_TRUNC('day', payout.tms_transaction_date)                                      AS created_date_payout,
        ABS(payout.amount_usd)                                                              AS payout_amount_usd,
        DATEDIFF('hour', load_payin_table.created_at, payout.created_at_payout)             AS diff_hour_payin_to_payout,
        CAST(diff_hour_payin_to_payout / 24 AS INT)                                         AS diff_day_to_payout,
        ROW_NUMBER() OVER (PARTITION BY profile_id ORDER BY diff_hour_payin_to_payout)      AS rn,
        *

    FROM load_payin_table
    LEFT JOIN load_contractor_balances_with_withdrawals_financial_account payout USING(profile_id)
    WHERE diff_hour_payin_to_payout >= 0
),
final AS (
    SELECT DISTINCT
        pay_in_week_day,
        previous_payout_financial_account,
        diff_day_to_payout,
        SUM(payout_amount_usd) OVER (PARTITION BY diff_day_to_payout, previous_payout_financial_account, pay_in_week_day)   AS payout_per_day,
        SUM(payout_amount_usd) OVER (PARTITION BY previous_payout_financial_account, pay_in_week_day)                       AS total_payout,
        payout_per_day / total_payout                                                                                       AS ratio_payout_per_day

    FROM payin_and_payout_with_row_number
    WHERE rn = 1
    AND diff_day_to_payout < 10
)
SELECT
    *
FROM final;

SELECT
    *
FROM sand_antoninj_transformation.public.contractor_withdrawal_forecast_payin_to_payout_function;

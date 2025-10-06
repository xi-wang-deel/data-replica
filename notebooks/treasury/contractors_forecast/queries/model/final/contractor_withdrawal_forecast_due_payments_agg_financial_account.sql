SET start_date = '2023-01-01';

DROP TABLE IF EXISTS  sand_antoninj_transformation.public.contractor_withdrawal_forecast_due_contracts_agg_financial_account;
CREATE TABLE IF NOT EXISTS sand_antoninj_transformation.public.contractor_withdrawal_forecast_due_contracts_agg_financial_account AS
WITH date_range AS (
    SELECT
        DATEADD(day, SEQ4(), $start_date) AS generated_date
    FROM
        TABLE(GENERATOR(ROWCOUNT =>  365 * 2)) -- TODO - How to define a dynamic period
),
load_due_payments AS (
    SELECT
        *
    FROM sand_antoninj_transformation.public.contractor_withdrawal_forecast_due_contracts
),
final AS (
    SELECT
        generated_date,
        load_due_payments.payment_cycle_scale,
        load_due_payments.previous_payout_financial_account,
        load_due_payments.contract_type_group, -- v1
        COUNT(DISTINCT CASE WHEN due_at BETWEEN DATEADD(day, 1, generated_date) AND DATEADD(day, 2, generated_date) THEN contract_id END)       AS count_contract_due_next_days,
        AVG(CASE WHEN due_at BETWEEN DATEADD(day, 1, generated_date) AND DATEADD(day, 2, generated_date) THEN last_month_amount_usd END)        AS average_payment_next_day

    FROM date_range
        LEFT JOIN load_due_payments ON load_due_payments.due_date BETWEEN date_range.generated_date AND DATEADD(day, 14, generated_date)
    GROUP BY generated_date,
                load_due_payments.payment_cycle_scale,
                load_due_payments.previous_payout_financial_account,
                load_due_payments.contract_type_group
)
SELECT
    *
FROM final;

SELECT
    *
FROM sand_antoninj_transformation.public.contractor_withdrawal_forecast_due_contracts_agg_financial_account;
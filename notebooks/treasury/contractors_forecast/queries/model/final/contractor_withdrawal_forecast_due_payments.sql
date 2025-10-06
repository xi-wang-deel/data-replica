SET start_date = '2023-01-01';
SET end_date = '2025-01-01';

DROP TABLE IF EXISTS  sand_antoninj_transformation.public.contractor_withdrawal_forecast_due_contracts;
CREATE TABLE IF NOT EXISTS sand_antoninj_transformation.public.contractor_withdrawal_forecast_due_contracts AS
WITH load_payment_cycle AS (
    SELECT
        due_at,
        DATE_TRUNC('day', due_at) AS due_date,
        contract_id,
        payment_cycle_id

    FROM transformation.stg_deel_public.stg_deel_public__payment_cycle
    WHERE start_at >= $start_date
),
load_contracts AS (
    SELECT
        contract_id,
        contract_type,
        contract_type_group,
        contract_type_main,
        payment_cycle_scale,
        compensation_scale

    FROM analytics.dbt_contracts.dim_contracts
    WHERE 1=1
        AND contract_type_group IN ('fixed', 'payg', 'milestone')
),
average_monthly_pay_in AS (
    SELECT
        created_month,
        previous_payout_financial_account,
        contract_type_group,
        payment_cycle_scale,
        AVG(amount_usd) AS average_amount_usd

    FROM sand_antoninj_transformation.public.contractor_withdrawal_forecast_payin
    WHERE created_at >= $start_date
    GROUP BY ALL
),
load_pay_in AS (
    SELECT
        contract_id,
        profile_id,
        transaction_type,
        previous_payout_financial_account,
        created_at,
        created_month,
        paid_work_last_complete_month_amount_usd,
        average_amount_usd,
        IFF(paid_work_last_complete_month_amount_usd = 0, average_amount_usd, paid_work_last_complete_month_amount_usd) AS last_month_amount_usd

    FROM sand_antoninj_transformation.public.contractor_withdrawal_forecast_payin
    LEFT JOIN average_monthly_pay_in USING(created_month, previous_payout_financial_account, contract_type_group, payment_cycle_scale)
    WHERE created_at >= $start_date
),
final AS (
    SELECT
        *,
        ABS(DATEDIFF('m', due_at, load_pay_in.created_at)) AS diff_due_date_and_pay_in,
        ROW_NUMBER() OVER (PARTITION BY contract_id, due_date ORDER BY diff_due_date_and_pay_in) AS row_number_closest_pay_in

    FROM load_payment_cycle
        LEFT JOIN load_contracts USING(contract_id)
        LEFT JOIN load_pay_in USING(contract_id)
    QUALIFY row_number_closest_pay_in = 1
)
SELECT
    *
FROM final;

SELECT
    *
FROM sand_antoninj_transformation.public.contractor_withdrawal_forecast_due_contracts;
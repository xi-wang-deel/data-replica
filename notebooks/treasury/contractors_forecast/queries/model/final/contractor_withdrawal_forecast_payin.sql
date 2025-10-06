SET start_date = '2023-01-01';
SET end_date = '2024-09-01';

DROP TABLE IF EXISTS  sand_antoninj_transformation.public.contractor_withdrawal_forecast_payin;
CREATE TABLE IF NOT EXISTS sand_antoninj_transformation.public.contractor_withdrawal_forecast_payin AS WITH load_contractor_balances AS (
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
        DATE_TRUNC('month', created_at) AS created_month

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
),
load_invoices AS (
    SELECT
        contractor_tx_id,
        admin_invoice_cycle_type

    FROM analytics.dbt_postgres_rds.fact_invoices
    WHERE created_at >= $start_date
),
load_contract_payment_aggregates AS (
    SELECT
        contract_id AS payment_aggregate_contract_id,
        cycle_end_date,
        paid_work_last_complete_month_amount_usd

    FROM transformation.contracts.int_contract_payment_aggregates
    WHERE cycle_start_date >= $start_date
        AND contract_type_main = 'ic'
),
final AS (
    SELECT
        *,
        DATEDIFF('h', load_contract_payment_aggregates.cycle_end_date, balance_suroundings_pay_out.created_at) AS datediff_payin_cycle_end,
        ROW_NUMBER() OVER (PARTITION BY balance_suroundings_pay_out.contract_id, balance_suroundings_pay_out.transaction_id ORDER BY datediff_payin_cycle_end) AS rn

    FROM balance_suroundings_pay_out
    LEFT JOIN load_contracts USING(contract_id)
    LEFT JOIN load_contract_payment_aggregates ON load_contract_payment_aggregates.payment_aggregate_contract_id=balance_suroundings_pay_out.contract_id AND load_contract_payment_aggregates.cycle_end_date < balance_suroundings_pay_out.created_at
    LEFT JOIN load_invoices ON balance_suroundings_pay_out.transaction_id = load_invoices.contractor_tx_id
    WHERE 1=1
        AND transaction_type = 'pay_in'
    QUALIFY rn=1
)
SELECT
    *
FROM final;

SELECT
    *
FROM sand_antoninj_transformation.public.contractor_withdrawal_forecast_payin;


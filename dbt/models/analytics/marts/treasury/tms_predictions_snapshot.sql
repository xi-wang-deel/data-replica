{{ config(
    materialized = "snapshot",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ['daily'],
    unique_key = 'primary_key',
    strategy = 'check',
    check_cols = 'all',
) }}

select
    month,
    start_date,
    contract_id,
    {{ dbt_utils.surrogate_key(['contract_id', 'start_date']) }} as primary_key,
    contract_oid,
    employment_country,
    currency,
    payin_amount_forecast,
    payin_forecast_type,
    payout_amount_forecast,
    payout_forecast_type,
    net_payout_employee,
    net_payout_employee_type,
    contract_payin_pred_current_month as contract_payin_forecast,
    contract_payout_pred_current_month as contract_payout_forecast
from {{ ref('tms_predictions') }}

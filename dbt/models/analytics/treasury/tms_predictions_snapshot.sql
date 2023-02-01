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
    current_date() as day,
    employment_country,
    currency,
    {{ dbt_utils.surrogate_key(['day', 'employment_country', 'currency']) }} as primary_key,
    sum(payin_amount_forecast) as payin_amount_forecast,
    -- mode(payin_forecast_type) as most_common_payin_forecast_type,  -- is always invoice prediction so isn't useful
    sum(payout_amount_forecast) as payout_amount_forecast,
    -- mode(payout_forecast_type) as most_common_payout_forecast_type,
    sum(contract_payin_pred_current_month) as contract_payin_forecast,
    sum(contract_payout_pred_current_month) as contract_payout_forecast
from {{ ref('tms_predictions') }}
group by 1,2,3,4

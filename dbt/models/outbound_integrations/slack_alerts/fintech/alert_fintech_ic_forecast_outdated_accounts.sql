-- alert_fintech_ic_forecast_outdated_accounts.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with final as (
    select
        agg_column_display_name as financial_account,
        max(snapshot_saved_date) as latest_snapshot_date,
        max(snapshot_saved_date) = current_date() - 1 as is_updated
    from {{ ref('ic_forecast_model_output_daily_payout_snapshot') }}
    where agg_type = 'financial_account'
    group by all
)

select
    financial_account,
    latest_snapshot_date
from final
where is_updated = false

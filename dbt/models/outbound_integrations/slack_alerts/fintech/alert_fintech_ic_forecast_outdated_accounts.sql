-- alert_fintech_ic_forecast_outdated_accounts.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with final as (
    select
        agg_column_display_name as financial_account,
        max(snapshot_saved_date) as latest_snapshot_date,
        max(snapshot_saved_date) = current_date() - 1 as is_updated
    from {{ ref('ic_forecast_model_output_daily_payout_snapshot') }}
    where agg_type = 'financial_account'
    group by all
),

previous_alerts as (
    select
        f.value['FINANCIAL_ACCOUNT']::string as financial_account,
        f.value['LATEST_SNAPSHOT_DATE']::string as latest_snapshot_date
    from {{ ref('stg_deel_airflow__slack_alert_results') }} as r,
        lateral flatten(input => r.query_results) as f
    where r.dag_name = 'z_alert_fintech_ic_forecast_outdated_accounts'
)

select
    f.financial_account,
    f.latest_snapshot_date
from final as f
    left join previous_alerts as pa
        on
            f.financial_account = pa.financial_account
            and f.latest_snapshot_date = pa.latest_snapshot_date
where
    pa.financial_account is null
    and f.is_updated = false

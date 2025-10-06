-- alert_fintech_ic_forecast_input_account_cnt.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with final as (
    select
        snapshot_date,
        unique_financial_accounts,
        case
            when lag(unique_financial_accounts) over (order by snapshot_date) is null then null
            else
                round(
                    (unique_financial_accounts - lag(unique_financial_accounts) over (order by snapshot_date)) * 100.0
                    / lag(unique_financial_accounts) over (order by snapshot_date),
                    2
                )
        end as pct_change,
        case
            when pct_change > 0.05
                then 'Variation > 5%'
            else 'Stable (<5%)'
        end as variation_alert
    from {{ ref('rpt_ic_forecast_input_health_checks') }}
)

select
    snapshot_date,
    variation_alert
from final
where variation_alert = 'Variation > 5%'

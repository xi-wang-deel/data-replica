-- alert_fintech_ic_forecast_input_future_data.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with final as (
    select
        snapshot_date,
        count_future_records_pc,
        case
            when lag(count_future_records_pc) over (order by snapshot_date) is null then null
            else
                round(
                    (count_future_records_pc - lag(count_future_records_pc) over (order by snapshot_date)) * 100.0
                    / lag(count_future_records_pc) over (order by snapshot_date),
                    2
                )
        end as pct_change,
        case
            when pct_change > 0.30
                then 'Variation > 30%'
            else 'Stable (<30%)'
        end as variation_alert
    from {{ ref('rpt_ic_forecast_input_health_checks') }}
)

select
    snapshot_date,
    variation_alert
from final
where variation_alert = 'Variation > 30%'

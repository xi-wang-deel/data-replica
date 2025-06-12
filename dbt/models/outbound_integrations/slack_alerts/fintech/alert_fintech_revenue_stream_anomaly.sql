-- alert_fintech_revenue_stream_anomaly.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with final as (
    select
        month,
        revenue_stream,
        revenue_in_usd,
        round(div0(
            (revenue_in_usd - lag(revenue_in_usd) over (partition by revenue_stream order by month)),
            lag(revenue_in_usd) over (partition by revenue_stream order by month)
        ), 2) as pct_change
    from {{ ref('revenue_monthly_aggregate_snapshot') }}
    where
        dbt_valid_to is null
        and date_trunc(day, dbt_updated_at) = current_date()
)

select *
from final
where
    abs(pct_change) > 0.02
    and month != date_trunc(month, current_date())

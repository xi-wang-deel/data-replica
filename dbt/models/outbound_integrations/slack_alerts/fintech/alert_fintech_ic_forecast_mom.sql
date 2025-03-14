-- alert_fintech_ic_forecast_mom.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with table_1 as (
    select
        forecast_date,
        date_trunc(month, current_date()) as current_month,
        date_trunc(month, forecast_date) as month,
        date_trunc(month, dateadd(month, -1, current_date())) as previous_month,
        agg_column_display_name as financial_account,
        one_day_forecast_usd,
        snapshot_saved_date,
        snapshot_saved_date - 1 as previous_day_snapshot_saved_date
    from {{ ref('ic_forecast_model_output_daily_payout_snapshot') }}
    where
        agg_type = 'financial_account'
        and snapshot_saved_date in (current_date() - 1, current_date() - 2)
        and date_trunc(month, forecast_date) in (date_trunc(month, current_date()), date_trunc(month, dateadd(month, -1, current_date())))
),

current_month as (
    select
        financial_account,
        month,
        previous_month,
        sum(one_day_forecast_usd) as current_month_forecast_usd
    from table_1
    where
        month = current_month
        and snapshot_saved_date = current_date() - 1
    group by all

),

previous_month as (
    select
        financial_account,
        month,
        sum(one_day_forecast_usd) as previous_month_forecast_usd
    from table_1
    where
        month = previous_month
        and snapshot_saved_date = current_date() - 2
    group by all

),

final as (
    select
        current_month.financial_account,
        current_month.current_month_forecast_usd,
        previous_month.previous_month_forecast_usd,
        div0(
            abs((current_month.current_month_forecast_usd - previous_month.previous_month_forecast_usd)), previous_month.previous_month_forecast_usd
        ) as pct_change,
        case
            when previous_month.previous_month_forecast_usd is null then 'First Data Point'
            when pct_change > 0.5
                then 'Variation > 50%'
            else 'Stable (<50%)'
        end as variation_alert
    from current_month
        left join previous_month
            on
                current_month.financial_account = previous_month.financial_account
                and current_month.previous_month = previous_month.month

)

select *
from final
where variation_alert = 'Variation > 50%'

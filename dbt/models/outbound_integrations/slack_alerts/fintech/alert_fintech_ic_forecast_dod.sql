-- alert_fintech_ic_forecast_dod.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with table_1 as (
    select
        forecast_date,
        agg_column_display_name as financial_account,
        three_day_forecast_usd,
        snapshot_saved_date,
        snapshot_saved_date - 1 as previous_snapshot_saved_date
    from {{ ref('ic_forecast_model_output_daily_payout_snapshot') }}
    where
        snapshot_saved_date = forecast_date
        and agg_type = 'financial_account'
    qualify row_number() over (partition by agg_column_display_name order by snapshot_saved_date desc) = 1
),

table_2 as (
    select
        t1.forecast_date,
        t1.financial_account,
        t1.three_day_forecast_usd,
        t2.three_day_forecast_usd as previous_three_day_forecast_usd,
        t1.snapshot_saved_date,
        t1.previous_snapshot_saved_date
    from table_1 as t1
        left join {{ ref('ic_forecast_model_output_daily_payout_snapshot') }} as t2
            on
                t1.financial_account = t2.agg_column_display_name
                and t1.forecast_date = t2.forecast_date
                and t1.previous_snapshot_saved_date = t2.snapshot_saved_date
),

final as (
    select
        forecast_date,
        financial_account,
        div0(abs((three_day_forecast_usd - previous_three_day_forecast_usd)), previous_three_day_forecast_usd) as pct_change,
        case
            when previous_three_day_forecast_usd is null then '�\x8d First Data Point'
            when pct_change > 0.15
                then 'Variation > 15%'
            else 'Stable (<15%)'
        end as variation_alert
    from table_2
)

select *
from final
where variation_alert = 'Variation > 15%'

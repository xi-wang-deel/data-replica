-- manual_costs.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}


with source as (
    select *
    from {{ ref('paid_marketing_performance') }}
    where
        traffic_date >= current_date - 8
        and utm_medium not in ('paid-search', 'paid-social')
),

-- Calculate the % of observations each day where the checked field is NULL
daily_observations as (
    select
        traffic_date as observed_date,
        sum(cost) as observed_metric
    from source
    group by 1
),

{{ generate_anomaly_alerts(
    num_days=7,
    std_dev_threshold=3,
    alert_type='negative_positive'
    )
}} -- noqa

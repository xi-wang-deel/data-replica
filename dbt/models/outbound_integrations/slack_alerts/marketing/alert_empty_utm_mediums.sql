-- alert_empty_utm_mediums.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with source as (
    select *
    from {{ ref('new_business_attribution') }}
    where
        touched_at >= current_date - 8
        and (utm_source not in ('direct', 'Partner') or utm_source is null)
),

-- Calculate the % of observations each day where the checked field is NULL
daily_observations as (
    select
        touched_at::date as observed_date,
        count(case when utm_medium is null then 1 end) as num_null_observations,
        count(*) as num_observations,
        1.0 * num_null_observations / nullif(num_observations, 0) as observed_metric
    from source
    group by 1
),

{{ generate_anomaly_alerts(
    num_days=7,
    std_dev_threshold=3
    )
}} -- noqa

-- dbt_monitoring_alerts.sql

{{ config(
    schema = 'data_internal',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['daily']
) }}

with model_executions as (
    select *
    from {{ ref('fact_dbt_model_executions') }}
    where model not like 'stg_%' and resource_type = 'model'
),

daily_execution as (
    select
        model,
        dbt_run_started_at::date as run_date,
        avg(execution_time_seconds_snowflake) as avg_execution_time_secs
    from model_executions
    where dbt_run_started_at > current_date - 45
    group by 1, 2
),

with_previous as (
    select
        *,
        avg(avg_execution_time_secs) over (
            partition by model
            order by run_date
            rows between 14 preceding and 1 preceding
        ) as avg_execution_time_secs_last_14d,
        stddev(avg_execution_time_secs) over (
            partition by model
            order by run_date
            rows between 14 preceding and 1 preceding
        ) as stddev_execution_time_secs_last_14d
    from daily_execution
),

with_calculations as (
    select
        *,
        avg_execution_time_secs - avg_execution_time_secs_last_14d as daily_diff_secs,
        1.0 * daily_diff_secs / nullif(stddev_execution_time_secs_last_14d, 0) as daily_diff_stddevs
    from with_previous
),

with_alerts as (
    select
        *,
        case
            when daily_diff_stddevs > 5 and avg_execution_time_secs > 15
                then 1
        end as alert
    from with_calculations
    where run_date > current_date - 30
)

select
    {{ dbt_utils.generate_surrogate_key(['run_date', 'model']) }} as unique_key,

    -- Dates
    run_date,

    -- Strings
    model,

    -- Booleans
    coalesce(alert = 1, false) as is_anomaly,

    -- Numerics
    avg_execution_time_secs,
    avg_execution_time_secs_last_14d,
    stddev_execution_time_secs_last_14d,
    daily_diff_secs,
    daily_diff_stddevs

from with_alerts
qualify count(alert) over (
    partition by model
    order by run_date
    rows between 7 preceding and 1 preceding
) = 0

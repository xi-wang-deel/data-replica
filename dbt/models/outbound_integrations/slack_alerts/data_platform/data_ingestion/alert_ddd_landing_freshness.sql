-- alert_ddd_landing_freshness.sql

{{ 
    config(
        materialized = 'view',
        database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
        schema = 'slack_alerts',
        tags = ['slack_alerts'],
    )
}}

{% set metric_queries = [] %}
{% set base_event_distribution_queries = [] %}

{% set landing_tables_query %}
    select table_name
    from {{ ref('stg_snowflake_public__information_schema') }}
    where table_schema = 'DDD_L2'
    and db = 'LANDING'
    and table_type = 'BASE TABLE'
{% endset %}

{% set base_event_distribution_query = """
    base_event_distribution_{table_name} as (
        select
            to_char(date_trunc('hour', _processing_timestamp), 'HH24:00') as event_time,
            to_char(date_trunc('hour', _processing_timestamp), 'DY') as event_week_day,
            CASE WHEN DAY(_processing_timestamp) <= 7 THEN 1
            WHEN DAY(_processing_timestamp) BETWEEN 8 AND 14 THEN 2
            WHEN DAY(_processing_timestamp) BETWEEN 15 AND 21 THEN 3
            WHEN DAY(_processing_timestamp) BETWEEN 22 AND 28 THEN 4
            ELSE 5 END as event_month_week,
            date_trunc('hour', _processing_timestamp) as event_date,
            count(*) as total_hourly_events
        from landing.ddd_l2.{table_name}
        where _version != 9999 -- Removes manual historical data loading
        group by event_date, event_time, event_week_day, event_month_week
    ),
    event_distribution_statistics_{table_name} as (
        select
            event_time,
            event_week_day,
            event_month_week,
            median(total_hourly_events) as median_hourly_events
        from base_event_distribution_{table_name}
        where event_date >= dateadd('day', -91, current_timestamp())
        and event_date <= dateadd('day', -1, current_timestamp())
        group by event_time, event_week_day, event_month_week
    )
""" %}

{% set base_metrics_query = """
    select
        '{table_name}' as table_name,
        coalesce(source.event_date, current_timestamp) as event_date,
        coalesce(source.event_time, stats.event_time) as event_time,
        coalesce(source.event_week_day, stats.event_week_day) as event_week_day,
        coalesce(source.event_month_week, stats.event_month_week) as event_month_week,
        coalesce(source.total_hourly_events, 0) as total_hourly_events,
        coalesce(stats.median_hourly_events, 0) as median_hourly_events,
        greatest(((coalesce(total_hourly_events, 0) / coalesce(stats.median_hourly_events, 1)) - 1)  * 100 * -1, 0) as percentage_of_missing_records
    from base_event_distribution_{table_name} source
    full outer join event_distribution_statistics_{table_name} stats
        on source.event_time = stats.event_time
    and source.event_week_day = stats.event_week_day
    and source.event_month_week = stats.event_month_week
    where source.event_date >= dateadd('hour', -24, current_timestamp())
    or source.event_date is null
""" %}

{% for table in run_query(landing_tables_query) %}
    {% do metric_queries.append(base_metrics_query.format(table_name=table[0])) %}
    {% do base_event_distribution_queries.append(base_event_distribution_query.format(table_name=table[0])) %}
{% endfor %}

{% set base_event_distribution_query = base_event_distribution_queries | join(",") %}
{% set metric_query = metric_queries | join("\nunion all\n") %}

select *
from (
    with {{ base_event_distribution_query }}
    {{ metric_query }}
)
where percentage_of_missing_records >= 15

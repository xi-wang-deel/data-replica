-- alert_ddd_raw_freshness.sql

{{ 
    config(
        materialized = 'view',
        database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
        schema = 'slack_alerts',
        tags = ['slack_alerts'],
    )
}}

{% set metric_queries = [] %}
{% set pending_events_queries = [] %}

{% set raw_tables_query %}
    select table_name
    from {{ ref('stg_snowflake_public__information_schema') }}
    where table_schema = 'DDD_L2'
    and db = 'RAW'
    and table_type = 'BASE TABLE'
    and table_name not in ('NATS_STREAMING_MERGE_CONTROL')
{% endset %}

{% set base_pending_events_query = """ 
    pending_events_{table_name} as (
        select count(*) as events,
               min(_source_ts_ms) as oldest_event_timestamp
        from landing.ddd_l2.stream_{table_name}
    )
""" %}

{% set base_metrics_query = """
    select
        '{table_name}' as table_name,
        to_timestamp_tz(coalesce(max(_record_merged_at), current_timestamp)) as last_record_merged_at,
        coalesce(datediff('minute', max(_record_merged_at), current_timestamp()), 0) as last_record_merged_minutes_ago,
        oldest_event_timestamp,
        coalesce(datediff('minute', oldest_event_timestamp, current_timestamp()), 0) as oldest_event_timestamp_minutes_age,
        coalesce(avg(datediff('minute', _source_ts_ms, _record_merged_at)), 0) as avg_record_merge_interval,
        coalesce(median(datediff('minute', _source_ts_ms, _record_merged_at)), 0) as median_record_merge_interval,
        pending_events.events as pending_events
    from raw.ddd_l2.{table_name}
    full join pending_events_{table_name} as pending_events
    where _source_ts_ms >= dateadd('hour', -24, current_timestamp())
    group by pending_events, oldest_event_timestamp
""" %}

{% for table in run_query(raw_tables_query) %}
    {% do metric_queries.append(base_metrics_query.format(table_name=table[0])) %}
    {% do pending_events_queries.append(base_pending_events_query.format(table_name=table[0])) %}
{% endfor %}

{% set pending_events_query = pending_events_queries | join(",") %}
{% set metric_query = metric_queries | join("\nunion all\n") %}

select *
from (
    with {{ pending_events_query }}
    {{ metric_query }}
)
where
    pending_events > 0
    and last_record_merged_minutes_ago >= 15
    and oldest_event_timestamp_minutes_age >= 15

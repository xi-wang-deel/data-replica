-- alert_snowflake_warehouse_change.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts', 'security_monitoring'],
) }}

with current_wh_state as (
    select
        lower(name) as name,
        lower(size) as size,
        lower(type) as type,
        min_cluster_count,
        max_cluster_count,
        enable_query_acceleration::text as enable_query_acceleration,
        query_acceleration_max_scale_factor
    from {{ ref('stg_snowflake_security_monitoring__warehouse_archive') }}
),

config_wh_state as (
    select
        lower(name) as name,
        lower(size) as size,
        lower(type) as type,
        min_cluster_count,
        max_cluster_count,
        enable_query_acceleration::text as enable_query_acceleration,
        query_acceleration_max_scale_factor
    from {{ ref('stg_snowflake_security_monitoring__account_warehouse_configurations') }}
),

combined as (
    select
        name,
        size,
        type,
        min_cluster_count,
        max_cluster_count,
        enable_query_acceleration,
        query_acceleration_max_scale_factor,
        'current' as source
    from current_wh_state

    union all

    select
        name,
        size,
        type,
        min_cluster_count,
        max_cluster_count,
        enable_query_acceleration,
        query_acceleration_max_scale_factor,
        'config' as source
    from config_wh_state
),

unpivoted as (
    select
        name,
        lower(metric) as metric,
        value,
        source
    from combined
        unpivot (
            value for metric in (
                size,
                type,
                min_cluster_count,
                max_cluster_count,
                enable_query_acceleration,
                query_acceleration_max_scale_factor
            )
        )
),

last_changed_by as (
    select
        lower(warehouse_name) as warehouse_name,
        max_by(user_name, timestamp) as last_changed_by,
        max_by(query_id, timestamp) as query_id,
        max(timestamp) as last_changed_at
    from snowflake.account_usage.warehouse_events_history
    where event_name = 'ALTER_WAREHOUSE'
    group by warehouse_name
),

final as (
    select
        name,
        metric,
        max(case when source = 'config' then value end) as config_value,
        max(case when source = 'current' then value end) as current_value
    from unpivoted
    group by name, metric
    order by name, metric
)

select
    f.*,
    lcb.last_changed_by,
    lcb.last_changed_at
from final as f
    left join last_changed_by as lcb
        on f.name = lcb.warehouse_name
where f.current_value != f.config_value

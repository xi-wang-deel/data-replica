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

select *
from final
where current_value != config_value

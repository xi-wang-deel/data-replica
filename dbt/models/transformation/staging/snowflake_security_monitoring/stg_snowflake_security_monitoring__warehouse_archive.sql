-- stg_snowflake_security_monitoring__warehouse_archive

{{
  config(
    materialized = 'view',
    schema = 'snowflake_security_monitoring',
    tags = ['security_monitoring']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        uuid,
        run_id,

        -- Strings
        name,
        owner,
        running,
        auto_suspend,
        pendings,
        provisioning,
        other,
        state,
        actives,
        suspended,
        scaling_policy,
        min_cluster_count,
        quiescing,
        failed,
        size,
        max_cluster_count,
        started_clusters,
        enable_query_acceleration,
        updated_on,
        is_default,
        is_current,
        resumed_on,
        type,
        created_on,
        auto_resume,
        resource_monitor,
        query_acceleration_max_scale_factor,
        comment,
        available,
        queued,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        run_timestamp

    from {{ source('security_monitoring', 'warehouse_archive') }}
)

select *
from final

-- stg_snowflake_security_monitoring__account_warehouse_configurations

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

        -- Strings
        name,
        size,
        max_cluster_count,
        enable_query_acceleration,
        type,
        min_cluster_count,
        query_acceleration_max_scale_factor,
        auto_suspend

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other

    from {{ source('security_monitoring', 'account_warehouse_configurations') }}
)

select *
from final

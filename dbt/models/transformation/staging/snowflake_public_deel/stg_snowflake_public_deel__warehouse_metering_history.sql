-- stg_snowflake_public_deel__warehouse_metering_history.sql

{{
  config(
    materialized = 'view',
    schema = 'snowflake_public',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        -- IDs
        warehouse_id,

        -- Strings
        organization_name,
        account_name,
        region,
        service_type,
        account_locator,
        warehouse_name,

        -- Numerics
        credits_used,
        credits_used_compute,
        credits_used_cloud_services,

        -- Booleans

        -- Dates
        -- Timestamp
        start_time,
        end_time

    from {{ source('snowflake_org_usage', 'warehouse_metering_history') }}
)

select *
from final

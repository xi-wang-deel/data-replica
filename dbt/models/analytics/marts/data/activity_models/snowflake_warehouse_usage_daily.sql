-- snowflake_warehouse_usage_daily.sql

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['bi_daily']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date(start_time)', 'warehouse_id', 'account_name']) }} as unique_key,
        date(start_time) as date,
        warehouse_id,
        warehouse_name,
        account_name,
        sum(credits_used) as credits_used,
        sum(credits_used_compute) as credits_used_compute,
        sum(credits_used_cloud_services) as credits_used_cloud_services,
        sum(credits_used_compute * 3.04) as compute_spend_usd
    from {{ ref('stg_snowflake_public_deel__warehouse_metering_history') }}
    group by all
)

select *
from final

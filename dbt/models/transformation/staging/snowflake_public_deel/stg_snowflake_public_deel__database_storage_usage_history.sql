-- stg_snowflake_public_deel__database_storage_usage_history.sql

{{
  config(
    materialized = 'view',
    schema = 'snowflake_public',
    tags = ['daily']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['usage_date', 'organization_name', 'account_name', 'database_id']) }} as unique_key,
        usage_date,
        organization_name,
        account_name,
        account_locator,
        database_id,
        database_name,
        region,
        average_database_bytes,
        average_failsafe_bytes,
        round(average_database_bytes / power(1024, 3), 11) as average_database_gigabytes,
        round(average_failsafe_bytes / power(1024, 3), 11) as average_failsafe_gigabytes,
        deleted
    from {{ source('snowflake_org_usage', 'database_storage_usage_history') }}
)

select *
from final

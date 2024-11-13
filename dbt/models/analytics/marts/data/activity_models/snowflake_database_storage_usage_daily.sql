-- snowflake_database_storage_usage_daily.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'unique_key',
    incremental_strategy = 'merge',
    schema = 'data_internal',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['daily']
) }}

with final as (
    select
        unique_key,
        usage_date,
        account_name,
        database_name,
        upper(database_name) ilike 'SAND_%' as is_sandbox_db,
        upper(database_name) ilike 'PR%' as is_pr_db,
        average_database_gigabytes,
        average_failsafe_gigabytes,
        deleted
    from {{ ref('stg_snowflake_public_deel__database_storage_usage_history') }}

    {% if is_incremental() %}
        where usage_date >= (select coalesce(max(usage_date), '1900-01-01') from {{ this }})
    {% endif %}
)

select *
from final

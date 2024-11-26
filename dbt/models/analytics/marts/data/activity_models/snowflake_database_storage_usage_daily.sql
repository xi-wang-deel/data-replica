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
        {{ dbt_utils.generate_surrogate_key(['account_name', 'database_name', 'usage_date']) }} as unique_key,
        account_name,
        database_name,
        usage_date,
        date_trunc('month', usage_date) as usage_month,
        max(usage_date) over (partition by account_name, database_name, usage_month) as last_update_at,
        coalesce(usage_date = last_update_at, false) as is_month_final_state,
        upper(database_name) ilike 'SAND_%' as is_sandbox_db,
        upper(database_name) ilike 'PR%' as is_pr_db,
        case
            when is_pr_db then 'PR'
            when is_sandbox_db then 'SANDBOX'
            else database_name
        end as group_database_name,
        average_database_gigabytes,
        average_failsafe_gigabytes,
        average_failsafe_gigabytes + average_database_gigabytes as average_total_storage_gigabytes,
        deleted
    from {{ ref('stg_snowflake_public_deel__database_storage_usage_history') }}

    {% if is_incremental() %}
        where date_trunc('month', usage_date) >= (select add_months(coalesce(max(date_trunc('month', usage_date)), '1900-01-01'), -1) from {{ this }})
    {% endif %}

    qualify database_id = max(database_id) over (partition by account_name, database_name)
)

select * exclude (last_update_at, usage_month)
from final

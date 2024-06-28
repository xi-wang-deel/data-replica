-- rpt_sales_crediting_bookings_original_daily.sql

{{ config(
    materialized = 'incremental',
    full_refresh = false,
    on_schema_change = 'sync_all_columns',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['daily']
) }}

with final as (
    select
        *,
        current_date - interval '1 day' as partition_date
    from {{ ref('rpt_sales_crediting_bookings_original') }}
    where
        date_trunc(month, credit_at) >= date_trunc(month, current_date - interval '1 month') -- Append only current and last month
        {% if is_incremental() %}
            and current_date > (select max(partition_date) from {{ this }}) + interval '1 day'
        {% endif %}
)

select * from final

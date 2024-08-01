-- rpt_sales_crediting_bookings_original_daily

{{ config(
    materialized = 'incremental',
    transient = false,
    full_refresh = false,
    on_schema_change = 'append_new_columns',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['hourly']
) }}

with final as (
    select
        *,
        current_date - interval '1 day' as partition_date
    from {{ ref('rpt_sales_crediting_bookings_original') }}
    where
        date_trunc(month, credit_at) >= date_trunc(month, current_date - interval '1 month') -- Append only current and last month
        {% if is_incremental() %} and current_date > (select max(partition_date) from {{ this }}) + interval '1 day' {% endif %} -- noqa
)

select * from final

-- rpt_sales_crediting_bookings_original_daily

{{ config(
    materialized = 'incremental',
    transient = false,
    full_refresh = false,
    on_schema_change = 'append_new_columns',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['hourly'],
    enabled = false
) }}

with final as (
    select
        *,
        current_date - interval '1 day' as partition_date
    from {{ ref('rpt_sales_crediting_bookings_original') }}
    {% if is_incremental() %}
        where current_date > (select max(partition_date) from {{ this }}) + interval '1 day'
    {% endif %} -- noqa
)

select * from final

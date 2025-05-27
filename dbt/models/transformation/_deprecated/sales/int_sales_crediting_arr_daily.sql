-- int_sales_crediting_arr_daily.sql
-- daily snapshot used to get the 3rd business day of each month
{{ config(
    materialized = 'incremental',
    transient = false,
    full_refresh = false,
    on_schema_change = 'sync_all_columns',
    schema = 'sales',
    tags = ['hourly'],
    enabled = false
) }}

with final as (
    select
        * exclude (contract_id),
        contract_id::numeric(38, 5) as contract_id,
        current_date - interval '1 day' as partition_date,
        {{ dbt_utils.generate_surrogate_key(['uid', 'partition_date']) }} as unique_key


    from {{ ref('int_sales_crediting_arr_live') }}
    where
        date_trunc(month, crediting_date) >= date_trunc(month, current_date - interval '1 month') -- Append only current and last month
    {% if is_incremental() %} and current_date > (select max(partition_date) from {{ this }}) + interval '1 day' {% endif %} -- noqa
)

select * from final

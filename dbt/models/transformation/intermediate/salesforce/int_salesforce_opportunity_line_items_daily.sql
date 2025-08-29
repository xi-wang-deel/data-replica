-- int_salesforce_opportunity_line_items_daily.sql

{{ config(
    schema = 'salesforce',
    materialized = 'incremental',
    transient = false,
    unique_key = 'unique_key',
    on_schema_change = 'sync_all_columns',
    tags = ['daily']
) }}

with opportunity_line_items as (
    select
        *,
        coalesce(conversion_rate_c, 1) as conversion_rate
    from {{ ref('stg_salesforce_deel__opportunity_line_items_daily') }}
    where
        not is_deleted
        and not _fivetran_deleted
        {% if is_incremental() %}
            and partition_date > (select max(a.partition_date) from {{ this }} as a)
        {% endif %}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['id', 'partition_date']) }} as unique_key,
        partition_date,
        id as line_item_id,
        opportunity_id as opportunity_id,
        expected_mrr_currency_c / conversion_rate as expected_mrr,
        product_code,
        quantity as line_item_quantity,
        quantity_first_pay_cycle_c as line_item_quantity_first_pay_cycle,
        unit_price / conversion_rate as line_item_unit_price,
        list_price_cpq_c / conversion_rate as line_item_list_price
    from opportunity_line_items
)

select * from final

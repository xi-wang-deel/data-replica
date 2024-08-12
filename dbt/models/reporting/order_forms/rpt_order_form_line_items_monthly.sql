-- rpt_order_form_line_items_monthly

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'order_forms',
    tags = ['hourly']
) }}

with of_line_items as (
    select * from {{ ref('rpt_order_form_line_items') }}
),

month_array as (
    select dateadd(month, seq4(), '2023-01-01')::date as reporting_month
    from table(generator(rowcount => 240))
),

final as (
    -- maintain line item granularity
    select
        ma.reporting_month,
        li.source,
        li.sync_status,
        li.organization_id,
        li.organization_name,
        li.prepaid_contract_id,
        li.list_prepaid_contract_ids,
        li.has_multiple_prepaid_contract_ids,
        li.client_billing_entity_id,
        li.opportunity_id,
        li.line_item_id,
        li.product_code,
        li.product_name,
        li.product_year,
        li.primary_product_code,
        li.is_recurring,
        li.expected_monthly_recurring_revenue,
        li.expected_one_time_revenue,
        li.expected_monthly_recurring_revenue + li.expected_one_time_revenue as expected_revenue,
        li.quantity_type,
        li.expected_primary_recurring_quantity,
        li.expected_quantity,
    from of_line_items as li
        left join month_array as ma
            on
                li.expected_revenue_start_month <= ma.reporting_month
                and li.expected_revenue_end_month >= ma.reporting_month
)

select *
from final

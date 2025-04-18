-- rpt_order_form_line_items_monthly.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'order_forms',
    tags = ['daily']
) }}

--ci

with of_line_items as (
    select * from {{ ref('rpt_order_form_line_items') }}
),

month_array as (
    select date as reporting_month
    from {{ ref('dim_date') }}
    where day = 1
),

final as (
    -- maintain line item granularity
    select
        ma.reporting_month,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'prepaid_contract_id', 'line_item_id']) }} as unique_key,
        li.source,
        li.sync_status,
        li.organization_id,
        li.organization_name,
        li.prepaid_contract_id,
        li.client_billing_entity_id,
        li.opportunity_id,
        li.line_item_id,
        li.product_code,
        li.product_name,
        li.product_year,
        li.primary_product_code,
        li.is_recurring,
        li.committed_monthly_recurring_revenue as committed_recurring_revenue,
        li.committed_one_time_revenue,
        li.committed_monthly_recurring_revenue + li.committed_one_time_revenue as committed_revenue,
        li.quantity_type,
        li.committed_primary_recurring_quantity,
        li.committed_quantity,
        li.signed_at
    from of_line_items as li
        left join month_array as ma
            on
                li.committed_revenue_start_month <= ma.reporting_month
                and li.committed_revenue_end_month >= ma.reporting_month
)

select *
from final

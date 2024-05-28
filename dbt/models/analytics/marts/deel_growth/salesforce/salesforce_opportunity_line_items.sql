-- salesforce_opportunity_line_items

{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with product_codes as (
    select
        product_code,
        product_name
    from {{ ref('stg_salesforce_deel__product_info') }}
    qualify row_number() over (partition by product_code order by product_last_modified_date desc) = 1
),

business_unit_mapping as (
    select * from {{ ref('stg_google_sheets_deel__map_sales_product_code_primary_product') }}
),

final as (
    select
        -- IDs
        oli.opportunity_id,
        oli.line_item_id,

        -- Strings
        oli.product_code,
        oli.line_item_name,
        pn.product_name,
        oli.line_item_country_name,
        oli.order_form_year,
        bu.primary_product_code,
        bu.business_unit,

        -- Numerics
        oli.line_item_quantity,
        oli.line_item_quantity_first_pay_cycle,
        oli.line_item_unit_price,
        oli.line_item_list_price,
        oli.expected_mrr,
        oli.net_price,
        oli.discount,
        oli.order_form_minimum_payment,
        oli.order_form_duration,

        -- Booleans
        rank() over (
            partition by oli.opportunity_id, oli.product_code
            order by date_trunc('year', oli.order_form_start_date)
        ) = 1 as is_first_start_year,
        rank() over (
            partition by oli.opportunity_id, oli.product_code
            order by date_trunc('year', oli.first_invoice_date)
        ) = 1 as is_first_invoice_year,

        -- Dates
        oli.first_invoice_date,
        oli.order_form_start_date,
        oli.order_form_end_date,

        -- Timestamps
        oli.line_item_created_at,
        oli.line_item_last_modified_at

    from
        {{ ref('stg_salesforce_deel__opportunity_line_items') }} as oli
        left join product_codes as pn
            on oli.product_code = pn.product_code
        left join business_unit_mapping as bu
            on oli.product_code = bu.domain_product_name
)

select * from final

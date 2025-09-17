-- stg_salesforce_deel__opportunity_line_items.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with
opportunity_line_items as (
    select
        *,
        coalesce(conversion_rate_c, 1) as conversion_rate
    from {{ source('salesforce', 'opportunity_line_item') }}
    where
        not is_deleted
        and not _fivetran_deleted
),

final as (
    select
        -- IDs
        opportunity_id,
        id as line_item_id,
        product_2_id as product_id,

        -- Strings
        product_code,
        name as line_item_name,
        country_c as line_item_country_name,
        year_c as order_form_year,
        cross_sell_eligibility_c as cross_sell_eligibility,
        currency_iso_code as currency_code,
        entity_type_c as entity_type,

        -- Numerics
        dealhub_quantity_c as dealhub_quantity,
        quantity as line_item_quantity,
        quantity_first_pay_cycle_c as line_item_quantity_first_pay_cycle,
        unit_price / conversion_rate as line_item_unit_price,
        list_price_cpq_c / conversion_rate as line_item_list_price,
        net_price_per_unit_for_consumption_c / conversion_rate as net_price,
        total_price / conversion_rate as total_price,
        expected_mrr_currency_c / conversion_rate as expected_mrr,
        one_time_revenue_currency_c / conversion_rate as one_time_revenue,
        minimum_payment_c / conversion_rate as order_form_minimum_payment,
        dealhub_duration_c as order_form_duration,
        count_parallel_runs_c as count_parallel_runs,

        -- Dates
        first_invoice_date_c as first_invoice_date,
        start_date_c as order_form_start_date,
        end_date_c as order_form_end_date,

        -- Timestamps
        created_date as line_item_created_at,
        last_modified_date as line_item_last_modified_at

    from opportunity_line_items

)

select * from final

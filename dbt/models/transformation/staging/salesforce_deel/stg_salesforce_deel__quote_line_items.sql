-- stg_salesforce_deel__quote_line_items.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
) }}

with quote_line_items as (
    select
        *,
        coalesce(conversion_rate_c, 1) as conversion_rate
    from {{ source('salesforce', 'quote_line_item') }}
    where is_deleted = false
),

final as (
    select
        -- IDs
        id as quote_line_item_id,
        opportunity_line_item_id,
        quote_id,
        product_2_id as product_name_id,

        -- Strings
        country_c as country,
        year_c as line_item_year,
        currency_iso_code as currency_code,

        -- Numerics
        dealhub_duration_c as duration,
        dealhub_quantity_c as quantity,
        unit_price / conversion_rate as unit_price,
        discount,
        list_price / conversion_rate as list_price,
        net_price_per_unit_for_consumption_c / conversion_rate as sales_price,
        item_net_price_c / conversion_rate as total_price,
        null as dcr_fee_percent,
        dcr_fee_type_c as dcr_fee_type,
        ic_contract_type_c as ic_contract_type,

        -- Dates
        start_date_c as line_item_start_date,
        end_date_c as line_item_end_date,

        -- Timestamps
        created_date as quote_line_item_created_at

    from quote_line_items
)

select * from final

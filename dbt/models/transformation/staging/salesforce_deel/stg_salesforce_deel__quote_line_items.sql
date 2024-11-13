-- stg_salesforce_deel__quote_line_items.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
) }}

with final as (
    select
        -- IDs
        id as quote_line_item_id,
        opportunity_line_item_id,
        quote_id,
        product_2_id as product_name_id,

        -- Strings
        country_c as country,
        year_c as line_item_year,

        -- Numerics
        dealhub_duration_c as duration,
        dealhub_quantity_c as quantity,
        unit_price as unit_price,
        discount as discount,
        list_price as list_price,
        net_price_per_unit_for_consumption_c as sales_price,
        item_net_price_c as total_price,
        dcr_fee_percet_c as dcr_fee_percent,
        dcr_fee_type_c as dcr_fee_type,
        ic_contract_type_c as ic_contract_type,

        -- Dates
        start_date_c as line_item_start_date,
        end_date_c as line_item_end_date,

        -- Timestamps
        created_date as quote_line_item_created_at

    from {{ source('salesforce', 'quote_line_item') }}
    where is_deleted = false
)

select * from final

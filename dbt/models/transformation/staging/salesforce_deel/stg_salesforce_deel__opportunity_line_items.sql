-- stg_salesforce_deel__opportunity_line_items.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
        opportunity_id,
        id as line_item_id,

        -- Strings
        product_code,
        name as line_item_name,
        location_c as line_item_country_name,

        -- Numerics
        quantity as line_item_quantity,
        quantity_first_pay_cycle_c as line_item_quantity_first_pay_cycle,
        unit_price as line_item_unit_price,
        list_price as line_item_list_price,
        case
            when dealhub_quantity_c > 0 and year_c = 'Year 1' then total_price / nullif(dealhub_duration_c, 0)
            when dealhub_quantity_c > 0 and (year_c != 'Year 1' or year_c is null) then 0
            else quantity * unit_price
        end as dealhub_expected_mrr,
        expected_mrr_currency_c as expected_mrr,

        -- Dates
        first_invoice_date_c as first_invoice_date,

        -- Timestamps
        created_date as line_item_created_at,
        last_modified_date as line_item_last_modified_at

    from -- raw.salesforce.opportunity_line_items
        {{ source('salesforce', 'opportunity_line_item') }}

    where
        not is_deleted
        and not _fivetran_deleted
)

select * from final

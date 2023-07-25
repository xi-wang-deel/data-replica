-- stg_salesforce_deel__opportunity_line_items.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        opportunity_id,
        id as line_item_id,
        product_code,
        name as line_item_name,
        quantity as line_item_quantity,
        unit_price as line_item_unit_price,
        list_price as line_item_list_price,
        location_c as line_item_country_name,
        created_date as line_item_created_at,
        last_modified_date as line_item_last_modified_at

    from -- raw.salesforce.opportunity_line_items
        {{ source('salesforce', 'opportunity_line_item') }}

    where not is_deleted
)

select * from final

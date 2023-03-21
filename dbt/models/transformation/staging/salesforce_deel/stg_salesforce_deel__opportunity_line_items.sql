{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

select
    opportunity_id,
    product_code,
    quantity,
    created_date as created_at,
    last_modified_date as last_modified_at

from -- raw.salesforce.opportunity_line_items
    {{ source('salesforce', 'opportunity_line_item') }}

where is_deleted = false

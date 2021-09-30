{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id, 
    reference::int as contractor_id,
    billingAddressId as billing_address_id,
    deliveryAddressId as delivery_address_id,
    createdAt as created_at,
    updatedAt as updated_at,
    firstName as first_name, 
    lastName as last_name, 
    email
from {{ source('postgres_rds_cards', 'users') }}
where ServiceId = 4  -- PROD

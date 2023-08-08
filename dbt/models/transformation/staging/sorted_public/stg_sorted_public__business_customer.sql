-- stg_sorted_public__business_customer.sql

{{
  config(
    materialized = 'view',
    schema = 'sorted_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as business_customer_id,
        business_id,

        -- Strings
        first_name,
        last_name,
        business_name,
        email,
        replace(address:city, '"') as city,
        replace(address:street, '"') as street,
        replace(address:country, '"') as country,

        -- Numerics
        replace(address:zipCode, '"') as zipcode,
        vat_number,


        -- Booleans
        is_private_person,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_deleted,
        _fivetran_synced

        -- Semi-structured data


    from {{ source('sorted_public', 'businesscustomer') }}
    where not _fivetran_deleted
)

select *
from final

-- stg_deel_public__hofy_equipment.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as hofy_equipment_id,
        assignment_id,
        variant_id,
        contract_id,

        -- Strings
        rental_term,
        brand,
        product_name,
        category,
        status,

        -- Numerics

        -- Booleans

        -- Timestamps
        monthly_invoicing_start_date,
        created_at,
        updated_at,
        collection_requested_at,
        delivered_at,
        _fivetran_deleted,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public', 'hofy_equipments') }}
    where _fivetran_deleted = false
)

select *
from final

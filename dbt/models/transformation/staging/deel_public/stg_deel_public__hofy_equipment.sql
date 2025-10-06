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
        monthly_invoicing_start_date::timestamp_tz as monthly_invoicing_start_date,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        collection_requested_at::timestamp_tz as collection_requested_at,
        delivered_at::timestamp_tz as delivered_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public_stream', 'hofy_equipments') }}
    where "_meta/op" != 'd'
)

select *
from final

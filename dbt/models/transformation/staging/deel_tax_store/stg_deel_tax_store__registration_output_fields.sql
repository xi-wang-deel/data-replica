-- stg_deel_tax_store__registration_output_fields.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_tax_store',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as registration_output_field_id,
        registration_id,
        public_id,


        -- Strings
        name,
        display_name,
        data_type,
        group_old,
        description,
        status,

        -- Numerics

        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        dropdown_values,
        computed_from_fields

    from {{ source('deel_tax_store', 'registration_output_fields') }}
    where _fivetran_deleted = false
)

select *
from final

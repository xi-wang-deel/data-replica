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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(dropdown_values::varchar) as dropdown_values,
        parse_json(computed_from_fields::varchar) as computed_from_fields

    from {{ source('deel_tax_store_stream', 'registration_output_fields') }}
    where "_meta/op" != 'd'
)

select *
from final

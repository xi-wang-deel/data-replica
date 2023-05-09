-- stg_deel_public__custom_fields_countries.sql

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
        id as custom_field_country_id,
        custom_field_id,

        -- Strings
        country_code,

        -- Timestamps
        created_at,
        updated_at
    from {{ source('deel_public', 'custom_fields_countries') }}
    where _fivetran_deleted = false
)

select *
from final

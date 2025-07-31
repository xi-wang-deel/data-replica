-- stg_deel_public__custom_widget_entities

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as custom_widget_entity_id,
        -- IDs
        custom_widget_id,
        organization_id,
        entity_id

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'custom_widget_entities') }}
    where _fivetran_deleted = false
)

select *
from final

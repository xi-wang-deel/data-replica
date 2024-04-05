{{file_name}}

{{
  config(
    materialized = 'view',
    schema = {{schema_name}},
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
    from
        {{ source({{'schema_name'}}, {{'table_name'}}) }}
    where
        _fivetran_deleted = false
)

select *
from final

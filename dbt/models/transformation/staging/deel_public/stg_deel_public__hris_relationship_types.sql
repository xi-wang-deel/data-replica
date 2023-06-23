-- stg_deel_public__hris_relationship_types.sql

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
        id as hris_relationship_type_id,
        organization_id,

        -- Strings
        name,

        -- Booleans
        is_default,

        -- Timestamps
        created_at,
        updated_at
    from {{ source('deel_public', 'hris_relationship_types') }}
    where _fivetran_deleted = false
)

select *
from final

-- stg_deel_public__hris_relationship_types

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
        parent_name,
        child_name,

        -- Booleans
        is_default,
        is_mandatory,

        -- Timestamps
        created_at,
        updated_at
    from {{ source('deel_public', 'hris_relationship_types') }}
    where _fivetran_deleted = false
)

select *
from final

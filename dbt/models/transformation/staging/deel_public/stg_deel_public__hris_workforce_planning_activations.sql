-- stg_deel_public__hris_workforce_planning_activations

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as hris_workforce_planning_activation_id,
        -- IDs
        organization_id,
        -- Strings

        -- Numerics

        -- Booleans
        is_active,
        -- Dates
        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'hris_workforce_planning_activations') }}
    where _fivetran_deleted = false
)

select *
from final

-- stg_deel_employment__employment_cost_centers

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as employment_cost_center_id,
        employment_term_id,
        cost_center_id,

        -- Strings
        -- Numerics
        allocation_percentage,
        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_employment', 'employment_cost_centers') }}
    where
        _fivetran_deleted = false

)

select *
from final

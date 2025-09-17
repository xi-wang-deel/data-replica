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
        try_to_number(allocation_percentage::varchar) as allocation_percentage,
        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'employment_cost_centers') }}
    where
        "_meta/op" != 'd'

)

select *
from final

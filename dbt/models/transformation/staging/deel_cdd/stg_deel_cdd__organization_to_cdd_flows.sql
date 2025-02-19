-- stg_deel_cdd__organization_to_cdd_flows

{{
  config(
    materialized = 'view',
    schema = 'deel_cdd',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as cdd_organization_flow_id,

        -- IDs
        organization_id,

        -- Strings
        flow,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_cdd', 'organization_to_cdd_flows') }}
    where _fivetran_deleted = false
)

select *
from final

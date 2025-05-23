-- stg_deel_mobility__case_agents

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id,

        -- IDs
        organization_id,
        agent_id,
        case_id,

        -- Strings

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_mobility', 'case_agents') }}
    where _fivetran_deleted = false
)

select *
from final

--stg_deel_mobility__agents.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with final as (
    select
        --ids
        id as agent_id,
        profile_id,

        --strings
        role,

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_mobility', 'agents') }}
    where _fivetran_deleted = false
)

select *
from final

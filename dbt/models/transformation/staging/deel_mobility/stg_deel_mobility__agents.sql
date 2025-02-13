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
        public_profile_id,

        --strings
        role,
        status,
        type,

        --booleans
        is_internal,

        --timestamps
        last_assigned_at,
        inactive_expiration_date,
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_mobility', 'agents') }}
    where _fivetran_deleted = false
)

select *
from final

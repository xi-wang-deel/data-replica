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
        last_assigned_at::timestamp_ntz as last_assigned_at,
        inactive_expiration_date::timestamp_ntz as inactive_expiration_date,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_mobility_stream', 'agents') }}
    where "_meta/op" != 'd'
)

select *
from final

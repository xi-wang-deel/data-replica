--stg_deel_mobility__agents.sql

{{ config(
    materialized = "view",
    schema = "deel_mobility",
    tags = ["hourly", "transform"]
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
)

select *
from final

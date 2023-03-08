--stg_deel_mobility__profiles.sql

{{ config(
    materialized = "view",
    schema = "deel_mobility",
    tags = ["hourly", "transform"]
) }}

with final as (
    select
        --ids
        id,
        user_id,
        profile_id,

        --strings
        full_name,
        first_name,
        last_name,
        email,
        type,

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ active_snapshot('deel_mobility__profiles_snapshot') }}
)

select *
from final

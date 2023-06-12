--stg_deel_mobility__profiles.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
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
    from {{ source('deel_mobility', 'profiles') }}
    where _fivetran_deleted = false
)

select *
from final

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
        -- removed from source
        null::varchar as full_name,
        first_name,
        last_name,
        email,
        type,

        --timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_mobility_stream', 'profiles') }}
    where "_meta/op" != 'd'
)

select *
from final

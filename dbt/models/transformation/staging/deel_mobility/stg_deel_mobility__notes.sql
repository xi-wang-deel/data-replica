--stg_deel_mobility__notes.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with final as (
    select
        --ids
        id as note_id,
        process_id,
        profile_id,
        external_profile_id,

        --strings
        message,
        note_type,

        --boolean

        --timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

    from {{ source('deel_mobility_stream', 'notes') }}
    where "_meta/op" != 'd'
)

select *
from final

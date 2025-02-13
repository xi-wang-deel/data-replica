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
        created_at,
        updated_at

    from {{ source('deel_mobility', 'notes') }}
    where _fivetran_deleted = false
)

select *
from final

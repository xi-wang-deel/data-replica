-- stg_deel_mobility__event_log.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
    )
}}

with final as (
    select
        --ids
        id as event_id,
        process_id,
        profile_id,

        --strings
        type,

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced,

        -- semi-structured
        details

    from {{ source('deel_mobility', 'activity_events') }}
    where _fivetran_deleted = false
)

select *
from final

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
        null::varchar as profile_id,

        --strings
        null::varchar as type,

        --timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,

        -- semi-structured
        parse_json(details) as details

    from {{ source('deel_mobility_stream', 'activity_events') }}
    where "_meta/op" != 'd'
)

select *
from final

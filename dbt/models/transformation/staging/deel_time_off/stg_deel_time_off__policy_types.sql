-- stg_deel_time_off__policy_types.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as policy_type_id,
        uid::varchar as uid,

        -- Strings
        name,
        description,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_time_off_stream', 'policy_types') }}
    where "_meta/op" != 'd'
)

select *
from final

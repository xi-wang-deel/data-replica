-- stg_deel_time_off__policy_adopters.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as ID,
        policy_id::string as policy_id,
        uid::varchar as uid,

        -- Strings
        adopter_id,
        adopter_type,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_time_off_stream', 'policy_adopters') }}
    where "_meta/op" != 'd'
)

select *
from final

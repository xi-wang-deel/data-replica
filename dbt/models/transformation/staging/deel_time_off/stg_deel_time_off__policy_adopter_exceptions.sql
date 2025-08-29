-- stg_deel_time_off__policy_adopter_exceptions.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as policy_adopter_exception_id,
        uid::string as uid,
        policy_id::string as policy_id,
        adopter_id::string as adopter_id,

        -- Strings
        adopter_type,

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_time_off_stream', 'policy_adopter_exceptions') }}
    where "_meta/op" != 'd'
)

select *
from final

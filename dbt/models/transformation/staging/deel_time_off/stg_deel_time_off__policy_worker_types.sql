-- stg_deel_time_off__policy_worker_types.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as policy_worker_type_id,
        policy_id::string as policy_id,

        -- Strings
        worker_type,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_time_off_stream', 'policy_worker_types') }}
    where "_meta/op" != 'd'
)

select *
from final

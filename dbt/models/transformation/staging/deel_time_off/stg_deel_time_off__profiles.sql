-- stg_deel_time_off__profiles.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as time_off_profile_id,
        hris_profile_id::string as hris_profile_id,
        client_profile_id::string as client_profile_id,
        organization_id::string as organization_id,
        uid::varchar as uid,

        -- Strings
        null as country,
        null as worker_type,

        -- Numerics

        -- Dates
        null as end_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_time_off_stream', 'profiles') }}
    where "_meta/op" != 'd'
)

select *
from final

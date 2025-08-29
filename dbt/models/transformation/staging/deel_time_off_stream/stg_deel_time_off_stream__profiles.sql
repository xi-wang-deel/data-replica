-- stg_deel_time_off_stream__profiles

{{
  config(
    materialized = 'view',
    schema = 'deel_time_off_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id::string as ID,
        id::string as time_off_profile_id,

        -- IDs
        uid::varchar as uid,
        client_profile_id::string as client_profile_id,
        organization_id::string as organization_id,
        hris_profile_id::string as hris_profile_id,

        -- Strings
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans

        -- Dates
        hris_profile_start_date,

        -- Timestamps

        -- Semi-structured data

        -- Other
        updated_at,
        flow_published_at,
        created_at

    from {{ source('deel_time_off_stream', 'profiles_live') }}
    where "_meta/op" != 'd'
)

select *
from final

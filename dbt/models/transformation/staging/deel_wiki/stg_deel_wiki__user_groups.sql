-- stg_deel_wiki__user_groups.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    unique_key = 'user_group_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as user_group_id,
        userid as user_id,
        groupid as group_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        flow_published_at::timestamp_tz as _fivetran_synced, -- To be removed: This key was kept for downstream backward compatibility
        flow_published_at::timestamp_tz as _record_synced_at


        -- Semi-structured data

    from {{ source('wikijs_public_stream', 'usergroups') }}
    where "_meta/op" != 'd'
)

select *
from final

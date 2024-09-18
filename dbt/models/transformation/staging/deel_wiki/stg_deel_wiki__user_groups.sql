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
        _fivetran_synced


        -- Semi-structured data

    from {{ source('wiki_public', 'usergroups') }}
    where _fivetran_deleted = false
)

select *
from final

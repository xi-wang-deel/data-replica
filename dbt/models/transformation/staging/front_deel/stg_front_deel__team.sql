-- stg_front_deel__team.sql

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front']
) }}

with final as (
    select
        -- IDs
        a.id as team_id,

        -- Strings
        a.name as team_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        a._fivetran_synced as fivetran_synced,
        a._fivetran_deleted as fivetran_deleted

        -- Semi-structured data

    from {{ source('front_deel', 'team') }} as a
)

select *
from final
where fivetran_deleted = false

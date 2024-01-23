-- stg_front_deel__team_teammate.sql

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front']
) }}

with final as (
    select
        -- IDs
        a.team_id,
        a.teammate_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        a._fivetran_synced as fivetran_synced,
        a._fivetran_deleted as fivetran_deleted

        -- Semi-structured data

    from {{ source('front_deel', 'team_teammate') }} as a
)

select *
from final
where fivetran_deleted = false

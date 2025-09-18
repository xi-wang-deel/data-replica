-- stg_front_deel__team_inbox.sql

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        a.team_id,
        a.inbox_id,
        {{ dbt_utils.generate_surrogate_key(['a.team_id', 'a.inbox_id']) }} as unique_key,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        a._fivetran_synced as fivetran_synced,
        a._fivetran_deleted as fivetran_deleted

        -- Semi-structured data

    from {{ source('front_deel', 'team_inbox') }} as a
)

select *
from final
where fivetran_deleted = false

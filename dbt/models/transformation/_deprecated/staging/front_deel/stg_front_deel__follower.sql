-- stg_front_deel__follower.sql

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        a.conversation_id,
        a.teammate_id,
        {{ dbt_utils.generate_surrogate_key(['a.conversation_id', 'a.teammate_id']) }} as unique_key,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        a._fivetran_synced as fivetran_synced

        -- Semi-structured data

    from {{ source('front_deel', 'follower') }} as a
)

select *
from final

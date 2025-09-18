-- stg_front_deel__inbox_channel.sql

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        a.inbox_id,
        a.channel_id,
        {{ dbt_utils.generate_surrogate_key(['a.channel_id', 'a.inbox_id']) }} as unique_key,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        a._fivetran_synced as fivetran_synced,
        a._fivetran_deleted as fivetran_deleted

        -- Semi-structured data

    from {{ source('front_deel', 'inbox_channel') }} as a
)

select *
from final
where fivetran_deleted = false

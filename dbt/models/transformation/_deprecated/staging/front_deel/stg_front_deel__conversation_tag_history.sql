-- stg_front_deel__conversation_tag_history.sql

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
        a.tag_id,
        {{ dbt_utils.generate_surrogate_key(['a.conversation_id', 'a.tag_id', 'a.updated_at']) }} as unique_key,
        a.source_teammate_id,
        a.source_rule_id,

        -- Strings
        a.source_type as tag_source_type,
        a.event_type as tag_event_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        a.updated_at as tag_updated_at,
        a._fivetran_synced as fivetran_synced

        -- Semi-structured data

    from {{ source('front_deel', 'conversation_tag_history') }} as a
)

select *
from final

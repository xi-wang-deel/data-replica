-- stg_front_deel__conversation_status_history.sql

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['a.conversation_id', 'a.status', 'a.updated_at']) }} as unique_key,
        a.conversation_id,
        a.target_teammate_id,
        a.source_teammate_id,
        a.source_rule_id,

        -- Strings
        a.status as conversation_status,
        a.source_type as conversation_source_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        a.updated_at as conversation_updated_at,
        a._fivetran_synced as fivetran_synced

        -- Semi-structured data

    from {{ source('front_deel', 'conversation_status_history') }} as a
)

select *
from final

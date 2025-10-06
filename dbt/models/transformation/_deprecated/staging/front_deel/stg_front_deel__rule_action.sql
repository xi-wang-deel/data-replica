-- stg_front_deel__rule_action.sql

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        a.rule_id,
        {{ dbt_utils.generate_surrogate_key(['a.rule_id', 'a.index']) }} as unique_key,

        -- Strings
        a.action as rule_action,

        -- Numerics
        a.index as rule_index,

        -- Booleans

        -- Dates

        -- Timestamps
        a._fivetran_synced as fivetran_synced,
        a._fivetran_deleted as fivetran_deleted

        -- Semi-structured data

    from {{ source('front_deel', 'rule_action') }} as a
)

select *
from final
where fivetran_deleted = false

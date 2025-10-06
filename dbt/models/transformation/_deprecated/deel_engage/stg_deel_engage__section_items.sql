-- stg_deel_engage__section_items

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'section_item_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as section_item_id,
        item_id,
        section_id,
        draft_for_id,
        lineage_uuid,

        -- Strings
        type as section_item_type,

        -- Numerics
        position,

        -- Booleans
        is_completion_required,

        -- Dates
        created_at,
        updated_at,

        -- Timestamps
        _fivetran_synced

    from {{ source('zavvy_public', 'section_items') }}
    where
        _fivetran_deleted = false
)

select *
from final

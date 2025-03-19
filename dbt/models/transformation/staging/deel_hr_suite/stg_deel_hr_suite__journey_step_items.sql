-- stg_deel_hr_suite__journey_step_items

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as journey_step_items_id,

        -- IDs
        duplicated_from_id,
        draft_for_id,
        journey_step_id,
        item_id,
        attachable_sgid,
        lineage_uuid,

        -- Strings
        type_slug,

        -- Numerics
        position,

        -- Booleans
        is_completion_required,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        updated_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'journey_step_items') }}
    where _fivetran_deleted = false
)

select *
from final

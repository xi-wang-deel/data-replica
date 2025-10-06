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
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'journey_step_items') }}
    where "_meta/op" != 'd'
)

select *
from final

-- stg_deel_engage__sections

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'section_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as section_id,
        journey_id,
        draft_for_id,
        color_theme_id,

        -- Strings
        title as section_title,
        type as section_type,
        lineage_uuid,
        time_to_deadline_unit_slug,
        repeat_due_date_reminder_unit_slug,

        -- Numerics
        position,
        wait_days_from_last_section,
        optimal_group_learning_size,
        time_to_deadline_in_unit,
        repeat_due_date_reminder_in_unit,

        -- Booleans
        should_send_notification,
        is_using_new_content_html,
        should_send_due_date_reminder,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'sections') }}
    where
        _fivetran_deleted = false
)

select *
from final

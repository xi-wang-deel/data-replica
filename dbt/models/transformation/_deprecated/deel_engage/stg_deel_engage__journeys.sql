-- stg_deel_engage__journeys.sql

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'journey_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- ids
        id as journey_id,
        company_id,
        created_by_user_id,
        draft_for_id,
        visibility_id,
        recent_editor_id,

        -- strings
        title as journey_title,
        repetition_timezone,

        -- numerics
        repetition_frequency,

        -- booleans
        is_template,
        is_time_based,
        is_cohort_based,
        is_self_assignment_allowed,

        -- timestamps
        created_at,
        updated_at,
        recent_edit_at,
        archived_at,
        published_at,
        repetition_starts_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'journeys') }}
    where
        _fivetran_deleted = false
)

select *
from final

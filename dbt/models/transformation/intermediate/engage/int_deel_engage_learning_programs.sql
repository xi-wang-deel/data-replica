-- int_deel_engage_learning_programs

{{
  config(
    materialized = 'table',
    schema = 'engage',
    unique_key = 'journey_id',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['p.learning_program_id', 'j.journey_id']) }} as unique_key,
        p.learning_program_id,
        p.organization_id,
        p.title,
        j.journey_id,
        j.title as journey_title,
        r.position,
        r.is_completion_required,
        p.created_by_hris_organization_user_id,
        p.draft_for_id,
        p.marked_as_deleted_by_hris_organization_user_id,
        p.updated_by_hris_organization_user_id,
        p.is_time_based,
        p.is_self_enrollment_allowed,
        p.created_at,
        p.published_at,
        p.recently_edited_at,
        p.archived_at,
        p.marked_as_deleted_at,
        p.updated_at
    from {{ ref('stg_deel_hr_suite__learning_programs') }} as p
        inner join {{ ref('stg_deel_hr_suite__learning_program_resources') }} as r
            on p.learning_program_id = r.learning_program_id
        inner join {{ ref('stg_deel_hr_suite__journeys') }} as j

            on r.resourceable_id = j.journey_id
    where p.published_at is not null
)

select * from final

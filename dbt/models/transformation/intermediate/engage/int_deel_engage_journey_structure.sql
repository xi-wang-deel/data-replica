-- int_deel_engage_journey_structure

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
        {{ dbt_utils.generate_surrogate_key(['journeys.journey_id', 'steps.journey_step_id', 'step_items.journey_step_items_id']) }} as unique_key,
        journeys.journey_id as journey_id,
        journeys.organization_id as organization_id,
        journeys.title as journey_title,
        journeys.description,
        journeys.created_at as journey_created_at,
        journeys.created_by_hris_organization_user_id,
        journeys.published_at as journey_published_at,
        journeys.type_slug as journey_type,
        journeys.visibility_slug as visibility_type,
        steps.journey_step_id as step_id,
        steps.title as step_title,
        steps.created_at as step_created_at,
        step_items.journey_step_items_id as task_id,
        step_items.type_slug as task_type,
        step_items.created_at as task_created_at
    from {{ ref('stg_deel_hr_suite__journeys') }} as journeys
        left join {{ ref('stg_deel_hr_suite__journey_steps') }} as steps
            on journeys.journey_id = steps.journey_id
        left join {{ ref('stg_deel_hr_suite__journey_step_items') }} as step_items
            on steps.journey_step_id = step_items.journey_step_id
    -- filtering out drafts and unpublished journeys
    where journeys.draft_for_id is null and journeys.published_at is not null
)

select * from final

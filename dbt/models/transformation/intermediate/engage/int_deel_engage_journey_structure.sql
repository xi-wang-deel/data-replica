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
        {{ dbt_utils.generate_surrogate_key(['journeys.journey_id', 'sections.section_id', 'section_items.section_item_id']) }} as unique_key,
        journeys.journey_id::varchar as journey_id,
        journeys.company_id as company_id,
        journeys.journey_title,
        journeys.published_at as journey_published_at,
        journeys.visibility_id as visibility_id,
        sections.section_id as step_id,
        sections.section_title as step_title,
        sections.created_at as step_created_at,
        section_items.section_item_id as task_id,
        section_items.section_item_type as task_type,
        section_items.created_at as task_created_at
    from {{ ref('stg_deel_engage__journeys') }} as journeys
        left join {{ ref('stg_deel_engage__sections') }} as sections
            on journeys.journey_id = sections.journey_id
        left join {{ ref('stg_deel_engage__section_items') }} as section_items
            on sections.section_id = section_items.section_id
    -- filtering out drafts and unpublished journeys
    where journeys.draft_for_id is null and journeys.published_at is not null
)

select * from final

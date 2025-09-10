-- int_deel_engage_tags.sql

{{ config(
    materialized = 'table',
    primary_key = 'tagging_id',
    schema = 'engage',
    tags = ['daily', 'engage']
) }}

with
tags_activity as (
    select
        competency_category_competency_id,
        taggable_id,
        competency_category_id,
        taggable_type,
        created_at as tag_assigned_at
    from {{ ref('stg_deel_hr_suite__competency_category_competencies') }}
),

tags_properties as (
    select
        competency_category_id,
        created_by_hris_organization_user_id,
        organization_id,
        title as tag_title,
        created_at as tag_created_at
    from {{ ref('stg_deel_hr_suite__competency_categories') }}
),

final as (
    select
        tags_activity.competency_category_competency_id as tagging_id,
        tags_activity.taggable_id,
        tags_activity.competency_category_id,
        tags_properties.created_by_hris_organization_user_id,
        tags_properties.organization_id,
        tags_properties.tag_title,
        tags_activity.taggable_type,
        tags_properties.tag_created_at,
        tags_activity.tag_assigned_at
    from tags_activity
        left join tags_properties
            on tags_activity.competency_category_id = tags_properties.competency_category_id
)

select * from final

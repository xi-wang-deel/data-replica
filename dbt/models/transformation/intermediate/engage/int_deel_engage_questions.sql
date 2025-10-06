-- int_deel_engage_questions.sql

{{ config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['q.question_id','ao.answer_option_id']) }} as unique_key,
        q.question_id,
        q.created_by_hris_organization_user_id,
        q.versioned_question_id,
        q.recent_editor_hris_organization_user_id,
        q.organization_id,
        q.published_by_hris_organization_user_id,
        q.duplicated_from_id,
        q.text,
        q.description,
        q.published_at,
        q.updated_at as question_updated_at,
        q.created_at as question_created_at,
        ao.answer_option_id,
        ao.label,
        ao.value,
        ao.position,
        ao.is_text_answer_allowed,
        ao.is_text_answer_required,
        ao.is_ignored_in_analytics,
        ao.created_at as answer_option_created_at,
        ao.updated_at as answer_option_updated_at

    from {{ ref('stg_deel_hr_suite__questions') }} as q
        left join {{ ref('stg_deel_hr_suite__answer_options') }} as ao
            on q.question_id = ao.question_id
)

select * from final

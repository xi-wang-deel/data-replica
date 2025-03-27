-- int_deel_engage_answers.sql

{{ config(
    materialized = 'table',
    primary_key = 'unique_key',
    schema = 'engage',
    tags = ['daily', 'engage']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['a.answer_id','aoa.answer_option_answer_id']) }} as unique_key,
        a.answer_id,
        a.hris_organization_user_id,
        a.question_id,
        a.assignment_id,
        a.form_submission_id,
        a.calibrated_by_hris_organization_user_id,
        a.rich_text_answer,
        a.created_at as answer_created_at,
        a.updated_at as answer_updated_at,
        a.calibrated_at,
        aoa.answer_option_answer_id,
        aoa.answer_option_id,
        aoa.calibration_for_id,
        aoa.created_at as answer_option_answer_created_at,
        aoa.created_by_hris_organization_user_id

    from {{ ref('stg_deel_hr_suite__answers') }} as a
        left join {{ ref('stg_deel_hr_suite__answer_option_answers') }} as aoa
            on a.answer_id = aoa.answer_id
)

select * from final

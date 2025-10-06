-- int_deel_engage_health_and_safety_completions

{{ config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage']
) }}

with base as (
    select distinct
        u.hris_organization_user_id,
        u.organization_id,
        q.text,
        ao.label,
        f.assignable_type,
        f.assignable_id,
        f.created_at,
        f.updated_at
    from {{ ref('stg_deel_hr_suite__form_submission_scopes') }} as fss
        inner join {{ ref('stg_deel_hr_suite__form_submissions') }} as fs
            on fss.form_submission_id = fs.form_submission_id
        inner join {{ ref('stg_deel_hr_suite__assignments') }} as f
            on fss.scopeable_id = f.assignment_id
        inner join {{ ref('stg_deel_public__hris_organization_users') }} as u
            on f.assignee_hris_organization_user_id = u.hris_organization_user_id
        inner join {{ ref('stg_deel_hr_suite__answers') }} as a
            on fs.form_submission_id = a.form_submission_id
        inner join {{ ref('stg_deel_hr_suite__questions') }} as q
            on a.question_id = q.question_id
        left join {{ ref('stg_deel_hr_suite__answer_option_answers') }} as aoa
            on a.answer_id = aoa.answer_id
        left join {{ ref('stg_deel_hr_suite__answer_options') }} as ao
            on aoa.answer_option_id = ao.answer_option_id
        inner join {{ ref('stg_deel_hr_suite__form_submissions') }} as ffs
            on u.hris_organization_user_id = ffs.hris_organization_user_id
    where
        ao.label = 'Yes'
        and f.assignable_type = 'journey'
        and fss.scopeable_type_slug = 'assignment'
        and q.text = 'Do you need a certificate of completion?'

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['b.hris_organization_user_id','b.created_at', 'b.updated_at']) }} as unique_key,
        b.hris_organization_user_id,
        b.organization_id,
        b.text,
        b.label,
        b.assignable_type,
        b.assignable_id,
        j.title as journey_title,
        j.description as journey_description,
        b.created_at,
        b.updated_at
    from base as b
        left join {{ ref('stg_deel_hr_suite__journeys') }} as j
            on b.assignable_id = j.journey_id

)

select * from final

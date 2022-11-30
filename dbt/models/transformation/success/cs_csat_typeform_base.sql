{{ config(
    materialized = 'table',
    schema = 'success',
    unique_key = 'unique_record_id',
    tags = ['hourly', 'success']
) }}

-- Description: Base table for survey questions and answers

select
    tad.unique_record_id,
    tad.response_id as survey_id,
    dtq.endpoint,
    case
        when dtq.question_id = 'WQVFiPfuokdg' then 1
        when dtq.question_id = 'ACAO5L92cTA8' then 2
        when dtq.question_id = 'ZvlZQVWyRJMB' then 3
        when dtq.question_id = '9ZDA5hlt8sFq' then 4
        when dtq.question_id = 'f3VMW8jTgp2X' then 1
        when dtq.question_id = 'ChPgBYzfv8gO' then 2
        when dtq.question_id = 'QVZtKBcGSeUa' then 3
        when dtq.question_id = 'ccvliKwoUVhP' then 4
        when dtq.question_id = 'vqwz8NfBUhnE' then 1
        when dtq.question_id = 'b9wlppkhVAlu' then 2
        when dtq.question_id = 'BdoL19Dq0oYr' then 3
        when dtq.question_id = 'zdyE5QW7MNlo' then 4
        when dtq.question_id = 'Zrt9KN63bO1n' then 5
    end as question_order_numeric, -- create order of questions - based on CS Team
    dtq.question_id,
    dtq.title as question_title,
    case
        when dtq.question_id = 'WQVFiPfuokdg' then 'Team Rating'
        when dtq.question_id = 'ACAO5L92cTA8' then 'Platform Rating'
        when dtq.question_id = 'ZvlZQVWyRJMB' then 'Reason'
        when dtq.question_id = '9ZDA5hlt8sFq' then 'Reach Out'
        when dtq.question_id = 'f3VMW8jTgp2X' then 'CSM Rating'
        when dtq.question_id = 'ChPgBYzfv8gO' then 'Platform Rating'
        when dtq.question_id = 'QVZtKBcGSeUa' then 'Reason'
        when dtq.question_id = 'ccvliKwoUVhP' then 'Reach Out'
        when dtq.question_id = 'vqwz8NfBUhnE' then 'OBM Rating'
        when dtq.question_id = 'b9wlppkhVAlu' then 'Onboarding Rating'
        when dtq.question_id = 'BdoL19Dq0oYr' then 'Platform Rating'
        when dtq.question_id = 'zdyE5QW7MNlo' then 'Reason'
        when dtq.question_id = 'Zrt9KN63bO1n' then 'Reach Out'
    end as question_category, -- create abbreviated names for question titles, used for vitally columns
    tad.answer_field_ref as answer_id,
    tad.answer_field_type as answer_type,
    tad.type as answer_type_category,
    tad.value as answer_value,
    iff(tad.type = 'number', tad.value, null) as answer_value_numeric,
    iff(tad.type != 'number', tad.value, null) as answer_value_text,
    tad.survey_type,
    nullif(tad.hidden_obm_email,'') as obm_email,
    nullif(tad.hidden_csm_email,'') as csm_email,
    coalesce(csm_email, obm_email) as assignee_email,
    case
        when csm_email is not null then 'csm'
        when obm_email is not null then 'obm'
    end as assignee_type,
    case
        when tad.hidden_org_id ilike '%ORGANIZATION%' then null
        when replace(tad.hidden_org_id,',','') = '' then null
        else replace(tad.hidden_org_id,',','')
    end::numeric as organization_id,
    case
        when tad.hidden_user_id ilike '%PROFILE%' then null
        when replace(tad.hidden_user_id,',','') = '' then null
        else replace(tad.hidden_user_id,',','')
    end::numeric as profile_id,
    coalesce(nullif(tad.hidden_user_email,''),nullif(tad.hidden_email,'')) as profile_email,
    tad.submitted_at,
    tad.submitted_at = max(tad.submitted_at) over (partition by profile_id, tad.survey_type) as is_last_submission, -- last submission per user and survey type
    dtq.question_id in ('ACAO5L92cTA8', 'ChPgBYzfv8gO', 'BdoL19Dq0oYr') and tad.submitted_at = max(tad.submitted_at) over (partition by profile_id) as is_last_platform_rating, -- filter for platform rating questions, last submission per user
    tad.updated_at
from {{ ref('typeform_api_data') }} tad
    left join {{ ref('dim_typeform_questions') }} dtq
        on dtq.question_id = tad.answer_field_id
where tad.hidden_org_id not ilike '%ORGANIZATION%'
    and tad.hidden_user_id not ilike '%PROFILE%'
    and dtq.endpoint in ('dMKUxHlw', 'fiTacGjM', 'mgUwvsKu')

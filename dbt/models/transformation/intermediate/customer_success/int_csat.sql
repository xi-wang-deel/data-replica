-- int_csat

{{ config(
    materialized = 'table',
    schema = 'customer_success',
    unique_key = 'unique_record_id',
    tags = ['daily'],
) }}

with typeform_api_data as (
    select *
    from {{ ref('stg_typeform_deel__api_data') }}
    where
        organization_id is not null
        and endpoint in (
            'dMKUxHlw',
            'fiTacGjM',
            'mgUwvsKu',
            'dkXv5BrB',
            'mChFUBrz',
            'Stclo3y1',
            'forms/Stclo3y1/responses',
            'pagiY5uG',
            'Ku4xnuGR'
        ) -- filter to only include intended surveys
),

dim_typeform_questions as (
    select *
    from {{ ref('dim_typeform_questions') }}
),

typeform_data as (
    -- Legacy data : From June 2025 onwards csat data is collected through Gainsight.
    select
        -- IDs
        tad.unique_record_id,
        tad.survey_id,
        tad.organization_id::string as organization_id,
        dtq.question_id,
        null as participant_id,
        null as success_plan_gs_id,
        null as person_id,
        null as gs_company_id,
        null as success_plan_owner_id,
        null as pim_id,
        tad.endpoint,
        -- Strings
        tad.survey_type,
        dtq.question_title,
        dtq.question_category,
        null as survey_title,
        null as survey_name,
        null as name,
        null as email,
        null as pim_email,
        null as pim_name,
        null as obm_email,
        null as obm_name,
        'typeform' as survey_platform,
        -- Numerics
        tad.answer_value::int as csat_score,
        null as csat_percent,
        -- Timestamps
        tad.submitted_at,
        -- tad.updated_at
    from typeform_api_data as tad
        left join dim_typeform_questions as dtq
            on tad.question_id = dtq.question_id
    where tad.answer_type = 'opinion_scale'
        and tad.answer_type_category = 'number'
),

gs_csat_data as (
    select
        -- IDs
        csat.user_answer_id as unique_record_id,
        csat.survey_id,
        company.organization_id,
        csat.question_id,
        csat.participant_id,
        survey_participant.success_plan_gs_id,
        csat.person_id,
        csat.company_id as gs_company_id,
        success_plan.gs_owner_id as success_plan_owner_id,
        success_plan.pim_id,
        null as endpoint,
        -- Strings
        survey_question.survey_type,
        survey_question.question_title,
        survey_question.question_category,
        survey_view.title as survey_title,
        survey_view.name as survey_name,
        csat.name, 
        csat.email,
        pim.email as pim_email,
        pim.name as pim_name,
        obm.email as obm_email,
        obm.name as obm_name,
        'gainsight' as survey_platform,
        -- Numerics
        csat.csat_score,
        csat.csat_percent,
        -- Timestamps
        csat.created_at as submitted_at
    from {{ ref('stg_gainsight_deel__csat') }} as csat
    left join {{ ref('stg_gainsight_deel__survey_question') }} as survey_question
        on csat.question_id = survey_question.question_id
    left join {{ ref('stg_gainsight_deel__survey_view') }} as survey_view
        on csat.survey_id = survey_view.survey_id
    left join {{ ref('stg_gainsight_deel__survey_participant') }} as survey_participant
        on csat.participant_id = survey_participant.participant_id
    left join {{ ref('stg_gainsight_deel__success_plan') }} as success_plan
        on survey_participant.success_plan_gs_id = success_plan.success_plan_id
    left join {{ ref('stg_gainsight_deel__user') }} as pim
        on success_plan.pim_id = pim.gs_user_id
    left join {{ ref('stg_gainsight_deel__user') }} as obm
        on success_plan.gs_owner_id = obm.gs_user_id
    left join {{ ref('stg_gainsight_deel__company') }} as company
        on csat.company_id = company.gs_company_id
),

final as (
    select *
    from typeform_data
    union all
    select *
    from gs_csat_data
)

select *
from final
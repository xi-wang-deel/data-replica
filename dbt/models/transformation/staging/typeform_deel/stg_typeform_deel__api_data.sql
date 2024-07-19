-- stg_typeform_deel__api_data

{{ config(
    materialized = 'view',
    schema = 'typeform_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        unique_record_id,
        response_id as survey_id,
        try_cast(replace(hidden_org_id, ',', '') as integer) as organization_id,
        try_cast(replace(hidden_entity_id, ',', '') as integer) as entity_id,
        try_cast(replace(hidden_user_id, ',', '') as integer) as profile_id,
        answer_field_id as question_id,
        answer_field_ref as answer_id,
        survey_type as endpoint,

        -- Strings
        iff(question_id in ('Z4UkPtMbLFfX', 'KG11A6BEAL5n'), value, null) as country_answer, -- country is added as a question/answer
        max(country_answer) over (partition by survey_id) as country_name, -- use the answer for the country of the survey
        coalesce(nullif(hidden_user_email, ''), nullif(hidden_email, '')) as profile_email,
        trim(nullif(hidden_obm_email, '')) as obm_email,
        trim(nullif(hidden_csm_email, '')) as csm_email,
        coalesce(csm_email, obm_email) as manager_email,
        case
            when csm_email is not null then 'csm'
            when obm_email is not null then 'obm'
        end as manager_type,
        case
            when survey_type = 'mgUwvsKu' then 'Scale CSAT'
            when survey_type = 'dMKUxHlw' then 'CSM CSAT'
            when survey_type = 'fiTacGjM' then 'OBM CSAT'
            when survey_type = 'mChFUBrz' then 'OBM CSAT 4th Phase - GP'
            when survey_type = 'dkXv5BrB' then 'OBM CSAT - All GS'
            when survey_type = 'Stclo3y1' then 'OBM Onboarding Feedback Survey'
        end as survey_type,
        answer_field_type as answer_type,
        type as answer_type_category,
        value as answer_value,
        iff(type != 'number', value, null) as answer_value_text,

        -- Numerics
        iff(type = 'number', value, null) as answer_value_numeric,

        -- Booleans

        -- Dates

        -- Timestamps
        submitted_at,
        updated_at

        -- JSON
    from {{ ref('typeform_api_data') }}
    where
        organization_id is not null
        and endpoint in (
            'dMKUxHlw',
            'fiTacGjM',
            'mgUwvsKu',
            'dkXv5BrB',
            'mChFUBrz',
            'Stclo3y1'
        ) -- filter to only include intended surveys
)

select *
from final

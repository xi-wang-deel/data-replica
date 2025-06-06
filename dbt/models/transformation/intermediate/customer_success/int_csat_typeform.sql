-- int_csat_typeform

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

salesforce_user as (
    select
        user_id as sf_user_id,
        email
    from {{ ref('int_salesforce_users_daily') }}
    where
        email is not null
        and partition_date = max_partition_date
    qualify row_number() over (partition by email order by user_created_at asc) = 1 -- add qualify as some CS emails are duplicated in salesforce like success@deel.com
),

typeform_data as (
    select
        -- IDs
        tad.unique_record_id,
        tad.survey_id,
        tad.organization_id::string as organization_id,
        tad.entity_id,
        su.sf_user_id as sf_manager_id,
        case
            when tad.country_name is not null
                then {{ dbt_utils.generate_surrogate_key(['tad.organization_id', 'tad.country_name']) }}
        end as org_country_key,
        tad.profile_id::string as profile_id,
        dtq.question_id,
        tad.answer_id,
        tad.endpoint,

        -- Strings
        tad.country_name,
        tad.profile_email,
        tad.obm_email,
        tad.csm_email,
        tad.manager_email,
        tad.manager_type,
        tad.survey_type,
        dtq.question_title,
        dtq.question_category,
        tad.answer_type,
        tad.answer_type_category,
        tad.answer_value,
        tad.answer_value_text,

        -- Numerics
        tad.answer_value_numeric,
        dtq.question_order,

        -- Booleans 
        -- we do not include OBM CSAT 4th Phase - GP in the filters as there is only one valid survey response and we have a confirmation from CS to not consider it for the moment
        tad.question_id in ('f3VMW8jTgp2X') as is_csm_question,
        tad.question_id in ('vqwz8NfBUhnE', 'JiPLxZCWthEX', '6xLN1MU0KkMW') as is_obm_question,
        tad.question_id in ('aJNqxMVmOb2F') as is_pim_question,
        tad.question_id in ('b9wlppkhVAlu', 'l5hmOfHStY5f', '1bn1konNp3ix') as is_onboarding_question,
        tad.question_id in ('ACAO5L92cTA8', 'ChPgBYzfv8gO', 'BdoL19Dq0oYr', 'RscCZ0hcrSlT', '3NOtwPy7QJgN') as is_platform_question,
        tad.submitted_at = max(tad.submitted_at) over (partition by tad.profile_id, tad.survey_type) as is_last_submission, -- last submission per user and survey type
        is_platform_question and tad.submitted_at = max(tad.submitted_at) over (partition by tad.profile_id) as is_last_platform_rating, -- filter for platform rating questions, last submission per user

        -- Dates

        -- Timestamps
        tad.submitted_at,
        tad.updated_at

        -- JSON
    from typeform_api_data as tad
        left join dim_typeform_questions as dtq
            on tad.question_id = dtq.question_id
        left join salesforce_user as su
            on tad.manager_email = su.email
),

gs_csat_data as (
    select
        -- IDs
        cast(user_answer_id as varchar) as unique_record_id,
        cast(survey_id as varchar) as survey_id,
        cast(company_id as varchar) as organization_id,
        null as entity_id,
        null as sf_manager_id,
        null as org_country_key,
        cast(person_id as varchar) as profile_id,
        cast(question_id as varchar) as question_id,
        null as answer_id,
        null as endpoint,
        -- Strings
        null as country_name,
        null as profile_email,
        null as obm_email,
        null as csm_email,
        null as manager_email,
        null as manager_type,
        null as survey_type,
        null as question_title,
        null as question_category,
        score_type as answer_type,
        null as answer_type_category,
        cast(csat_percent as varchar) as answer_value,
        comment as answer_value_text,
        -- Numerics
        csat_score as answer_value_numeric,
        null as question_order,
        -- Booleans 
        cast(null as boolean) as is_csm_question,
        cast(null as boolean) as is_obm_question,
        cast(null as boolean) as is_pim_question,
        cast(null as boolean) as is_onboarding_question,
        cast(null as boolean) as is_platform_question,
        cast(null as boolean) as is_last_submission, 
        cast(null as boolean) as is_last_platform_rating, 
        -- Timestamps
        responded_date as submitted_at,
        modified_at as updated_at
    from {{ ref('stg_gainsight_deel__csat') }}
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

-- int_csat_typeform

{{ config(
    materialized = 'table',
    schema = 'success',
    unique_key = 'unique_record_id',
    tags = ['daily'],
) }}

with typeform_api_data as (
    select *
    from {{ ref('stg_typeform_deel__api_data') }}
    where endpoint in (
        'dMKUxHlw',
        'fiTacGjM',
        'mgUwvsKu',
        'dkXv5BrB',
        'mChFUBrz',
        'Stclo3y1'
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


final as (
    select
        -- IDs
        tad.unique_record_id,
        tad.survey_id,
        tad.organization_id,
        tad.entity_id,
        su.sf_user_id as sf_manager_id,
        case
            when tad.country_name is not null
                then {{ dbt_utils.generate_surrogate_key(['tad.organization_id', 'tad.country_name']) }}
        end as org_country_key,
        tad.profile_id,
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
        tad.submitted_at = max(tad.submitted_at) over (partition by tad.profile_id, tad.survey_type) as is_last_submission, -- last submission per user and survey type
        tad.question_id in ('ACAO5L92cTA8', 'ChPgBYzfv8gO', 'BdoL19Dq0oYr') and tad.submitted_at = max(tad.submitted_at) over (partition by tad.profile_id) as is_last_platform_rating, -- filter for platform rating questions, last submission per user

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
)

select *
from final

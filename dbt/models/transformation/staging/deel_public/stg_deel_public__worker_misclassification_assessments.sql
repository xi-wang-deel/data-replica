-- stg_deel_public__worker_misclassification_assessments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as misclassification_assessment_id,
        public_id,
        hris_profile_id,
        organization_id,
        assessment_questionnaire_id,
        -- Strings
        misclassification_assessment_result,
        status as assessment_status,
        -- Numerics
        version as assessment_version,
        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        ai_server_response::text as ai_server_response,
        questionnaire_answers::text as questionnaire_answers

    from {{ source('deel_public', 'worker_misclassification_assessments') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final

-- misclassification_assessments.sql
{{
  config(
    materialized = 'table',
    unique_key = 'misclassification_assessment_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_shield',
    tags = ['daily']
  )
}}


select

    -- IDs
    misclassification_assessment_id,
    public_id,
    hris_profile_id,
    organization_id,
    assessment_questionnaire_id,

    -- Strings
    misclassification_assessment_result,
    assessment_status,
    ai_server_response,
    questionnaire_answers,

    -- Numerics
    assessment_version,

    -- Timestamps
    created_at
        as updated_at

from {{ ref('stg_deel_public__worker_misclassification_assessments') }}

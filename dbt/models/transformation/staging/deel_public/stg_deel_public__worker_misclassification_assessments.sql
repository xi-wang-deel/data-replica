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
        case misclassification_assessment_result
            when 'Employee' then 'very high'
            when 'Ambiguous' then 'high'
            when 'Independent Contractor' then 'moderate'
        end as assessment_risk,

        -- Numerics
        version as assessment_version,
        -- Booleans
        ai_answered as is_ai_answered,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        ai_server_response::text as ai_server_response,
        questionnaire_answers::text as questionnaire_answers

    from {{ source('deel_public_stream', 'worker_misclassification_assessments') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
        and {{ filter_out_test_org_id('organization_id') }}
)

select *
from final

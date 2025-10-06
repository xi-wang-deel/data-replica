-- stg_deel_public__assessments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'assessment_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as assessment_id,
        assessmentquestionnaireid as assessment_questionnaire_id,
        contractid as contract_id,

        -- Booleans
        iseligible as is_eligible,

        -- Timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(answers) as answers

    from {{ source('deel_public_stream', 'assessments') }}
    where
        "_meta/op" != 'd'
        and deletedat is null
)

select *
from final

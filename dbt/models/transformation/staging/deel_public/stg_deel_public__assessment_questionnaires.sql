-- stg_deel_public__assessment_questionnaires.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'assessment_questionnaire_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as assessment_questionnaire_id,

        -- Strings
        country,
        type,

        -- Numbers
        version,

        -- Timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(questions) as questions

    from {{ source('deel_public_stream', 'assessmentquestionnaires') }}
    where
        "_meta/op" != 'd'
        and deletedat is null
)

select *
from final
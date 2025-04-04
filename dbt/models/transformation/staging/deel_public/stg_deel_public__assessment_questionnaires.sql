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
        createdat as created_at,
        updatedat as updated_at,

        -- Semi-structured data
        questions

    from {{ source('deel_public', 'assessmentquestionnaires') }}
    where
        _fivetran_deleted = false
        and deletedat is null
)

select *
from final

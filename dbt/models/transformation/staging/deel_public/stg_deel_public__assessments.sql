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
        createdat as created_at,
        updatedat as updated_at,

        -- Semi-structured data
        answers

    from {{ source('deel_public', 'assessments') }}
    where
        _fivetran_deleted = false
        and deletedat is null
)

select *
from final

-- stg_deel_public__shield_questionnaire_assessments.sql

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
        id as shield_questionnaire_assessments_id,
        contract_id,
        profile_id,
        assessment_questionnaire_id,

        -- Strings
        type,

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        answers

    from {{ source('deel_public', 'shield_questionnaire_assessments') }}
    where
        _fivetran_deleted = false
        and shield_questionnaire_assessments_id != '04a5c8f0-9ce6-4517-945c-48e29fd387de' -- temp fix until engineering investigation
)

select *
from final

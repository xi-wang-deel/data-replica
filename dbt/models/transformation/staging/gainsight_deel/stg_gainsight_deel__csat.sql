-- stg_gainsight_deel__csat.sql

{{
  config(
    materialized = 'view',
    schema = 'gainsight_deel',
    tags = ['gainsight']
  )
}}

with final as (
    select
        -- IDs
        gsid as gs_id,
        survey_id,
        person_id,
        question_id,
        user_answer_id,
        company_id,
        language_id,
        participant_id,
        company_person_id,
        -- Strings
        email,
        role,
        name,
        score_type,
        comment,
        -- Numbers
        csatpercent as csat_percent,
        csatscore as csat_score,
        -- Dates
        created_at,
        modified_by,
        modified_at,
        responded_date,
        created_by,
        -- Booleans
        deleted
    from {{ source('gainsight_customer_success', 'csat_survey_response') }}
    where _fivetran_deleted = false
)

select *
from final

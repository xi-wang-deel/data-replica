-- stg_deel_mobility__visa_immigration_assessment_questions.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with final as (
    select
        --ids
        id as via_question_id,
        assessment_id,

        --strings
        question,
        answer,

        --numerics

        --booleans

        --dates

        --timestamps
        created_at,
        updated_at,
        answered_at,
        _fivetran_synced
    from {{ source('deel_mobility', 'visa_immigration_assessment_questions') }}
    where _fivetran_deleted = false
)

select *
from final

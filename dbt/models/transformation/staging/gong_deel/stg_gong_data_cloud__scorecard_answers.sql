-- stg_gong_data_cloud__scorecard_answers.sql

{{ config(
    materialized = 'view',
    schema = 'gong_deel',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        answer_id,
        conversation_key,
        received_scorecard_user_id,
        gave_scorecard_user_id,

        -- Strings
        question_text,
        scorecard_name,
        answer_text,

        -- Numeric
        answer_score,

        -- Timestamps
        answer_created_datetime as answer_created_at,
        etl_modified_datetime as updated_at
    from {{ source('gong_data_cloud', 'scorecard_answers') }}
    where is_deleted = false
)

select *
from final

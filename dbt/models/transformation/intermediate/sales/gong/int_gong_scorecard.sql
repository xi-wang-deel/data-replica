-- int_gong_scorecard.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['bi_daily']
) }}

with scorecard_answers as (
    select *
    from {{ ref('stg_gong_data_cloud__scorecard_answers') }}
),

users as (
    select *
    from {{ ref('stg_gong_data_cloud__users') }}
),

final as (
    select
        -- IDs
        answer_id as unique_key,
        conversation_key,

        -- Strings
        concat(scorecard_giver.first_name, ' ', scorecard_giver.last_name) as scorecard_giver_name,
        scorecard_giver.email_address as scorecard_giver_email,
        concat(scorecard_receiver.first_name, ' ',scorecard_receiver.last_name) as scorecard_receiver_name,
        scorecard_receiver.email_address as scorecard_receiver_email,
        scorecard_name,
        question_text,
        answer_text,

        -- Numerics
        answer_score,

        -- Date
        answer_created_at::date as answer_created_date
    from scorecard_answers as sa
        left join users as scorecard_giver
            on scorecard_giver.user_id = sa.gave_scorecard_user_id
        left join users as scorecard_receiver
            on scorecard_receiver.user_id = sa.received_scorecard_user_id
    where scorecard_giver_name is not null
)

select *
from final
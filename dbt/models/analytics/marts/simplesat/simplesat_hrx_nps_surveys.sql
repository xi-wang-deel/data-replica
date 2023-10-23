{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "simplesat",
    tags = ['simplesat'],
    persist_docs={"relation": true, "columns": true}
) }}

select

    -- IDs
    id,
    question_id,
    ticket_id,
    survey_id,
    session,
    customer_id,

    -- Strings
    question_title,
    question_metric,
    question_type,
    sentiment,
    lag(session) over (partition by customer_id order by created) as previous_customer_session,
    lag(sentiment) over (partition by customer_id order by created) as previous_customer_sentiment,
    channel,
    iff(survey_name in ('HRX NPS 2023', 'HRX NPS Feb 2023'), 'HRX Onboarding NPS Survey', survey_name) as survey_name,
    answer_label,
    reason,
    customer_name,
    customer_email,
    customer_company_name,
    comment,
    follow_up_answer_comment,
    follow_up_answer_question_title,
    follow_up_answer_question_type,

    -- Numerics
    rating,

    -- Booleans
    is_primary,
    iff(
        previous_customer_sentiment in ('negative', 'neutral') and sentiment = 'positive'
        or previous_customer_sentiment = 'positive' and sentiment in ('negative', 'neutral'), true, null
    ) as is_converted_customer,

    -- Dates

    -- Timestamps
    created,
    question_modified,
    survey_modified,
    modified

    -- Variants

    -- Custom

from {{ ref('stg_simplesat__simplesat') }}
where
    question_metric = 'nps'
    and survey_name ilike '%NPS%'

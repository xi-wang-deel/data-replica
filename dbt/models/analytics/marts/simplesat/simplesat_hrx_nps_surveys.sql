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
    previous_customer_session,
    previous_customer_sentiment,
    channel,
    survey_name,
    answer_label,
    reason,
    customer_name,
    customer_email,
    customer_company_name,
    comment,
    follow_up_answer_comment,
    follow_up_answer_question_title,
    follow_up_answer_question_type,
    user_category_based_on_support_tickets_count_to_date,

    -- Numerics
    rating,

    -- Booleans
    is_primary,
    is_converted_customer,

    -- Dates

    -- Timestamps
    created,
    question_modified,
    survey_modified,
    modified

    -- Variants

    -- Custom

from
    {{ ref('int_simplesat__hrx_nps_surveys') }}

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'simplesat',
    tags = ['simplesat'],
) }}

with jira_nps_promoters_to_filter_out as (
    select
        opsf_nps_user_turned_promoter,
        opsf_customer_email,
        floor(opsf_nps_score) as opsf_nps_score,
        issue_key
    from
        {{ ref('int_jira_deel__issues') }}
    where opsf_nps_user_turned_promoter = 'Yes'
),

final as (

    select

    -- IDs
        s.id,
        s.question_id,
        s.ticket_id,
        s.survey_id,
        s.session,
        s.customer_id,

        -- Strings
        s.question_title,
        s.question_metric,
        s.question_type,
        s.sentiment,
        s.previous_customer_session,
        s.previous_customer_sentiment,
        s.channel,
        s.survey_name,
        s.answer_label,
        s.reason,
        s.customer_name,
        s.customer_email,
        s.customer_company_name,
        s.comment,
        s.follow_up_answer_comment,
        s.follow_up_answer_question_title,
        s.follow_up_answer_question_type,
        s.user_category_based_on_support_tickets_count_to_date,

        -- Numerics
        s.rating,

        -- Booleans
        s.is_primary,
        s.is_converted_customer,

        -- Dates

        -- Timestamps
        s.created,
        s.question_modified,
        s.survey_modified,
        s.modified

    -- Variants

    -- Custom

    from
        {{ ref('int_simplesat__hrx_nps_surveys') }} as s
        left join jira_nps_promoters_to_filter_out as n
            on
                s.customer_email = n.opsf_customer_email
                and s.rating = n.opsf_nps_score
    where n.opsf_customer_email is null
)

select *
from
    final

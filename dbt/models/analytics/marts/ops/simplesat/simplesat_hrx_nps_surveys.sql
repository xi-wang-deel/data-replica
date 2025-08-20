--simplesat_hrx_nps_surveys.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['simplesat']
) }}

with nps_surveys as (
    select *
    from {{ ref('int_simplesat__hrx_nps_surveys') }}
),

zd_users as (
    select *
    from {{ ref('int_zendesk_support_deel__users') }}
),

base_organization as (
    select *
    from {{ ref('base_organization') }}
),

customer_support_tickets_to_date as (
    select
        nps.customer_email,
        case
            when (count(t.ticket_id) = 0) then '1 - No Support Interaction'
            when (count(t.ticket_id) = 1) then '2 - Minimal Support Seekers'
            when (count(t.ticket_id) in ('2', '3')) then '3 - Occasional Support Users'
            when (count(t.ticket_id) in ('4', '5')) then '4 - Frequent Support Engagers'
            when (count(t.ticket_id) >= 6) then '5 - High Support Interactors'
        end as user_category_based_on_support_tickets_count_to_date
    from
        nps_surveys as nps
        left join zd_users as u
            on nps.customer_email = u.email
        left join {{ ref('stg_zendesk_support_deel__tickets') }} as t
            on
                u.user_id = t.requester_id
                and nps.created >= t.created_at
    group by 1
),

jira_nps_promoters_to_filter_out as (
    select
        coalesce(opsf_simplesat_survey_id, opsf_simplesat_id) as simplesat_survey_id,
        opsf_nps_user_turned_promoter,
        iff(
            coalesce(opsf_nps_first_call_result, opsf_nps_first_email_result, opsf_nps_second_call_result)
            is not null, true, false
        ) as was_nps_customer_contacted,
        opsf_customer_email,
        floor(opsf_nps_score) as opsf_nps_score,
        issue_key,
        is_opsf_nps_ai_response_related_to_phone_support
    from
        {{ ref('int_jira_deel__issues') }}
    where
        opsf_customer_email != 'tester@example.com'
    qualify row_number() over (partition by simplesat_survey_id order by issue_key desc) = 1 -- to prevent duplicate errors from OPS side breaking the pipeline, we only display the last record ilnked to an NPS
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
        s.profile_id,
        s.organization_id,
        s.contract_id,
        zdu.user_id as zd_user_id,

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
        t.user_category_based_on_support_tickets_count_to_date,
        s.survey_cohort as survey_cohort_month,
        s.cohort_category,
        s.survey_profile_type,
        bo.name as organization_name,

        -- Numerics
        s.rating,

        -- Booleans
        s.is_primary,
        s.is_converted_customer,
        n.issue_key,
        n.is_opsf_nps_ai_response_related_to_phone_support,
        n.opsf_nps_user_turned_promoter,
        n.was_nps_customer_contacted,

        -- Dates

        -- Timestamps
        s.created,
        s.question_modified,
        s.survey_modified,
        s.modified

        -- Variants

        -- Custom

    from
        nps_surveys as s
        left join jira_nps_promoters_to_filter_out as n
            on s.id::string = n.simplesat_survey_id::string
        left join base_organization as bo
            on s.organization_id = bo.organization_id
        left join zd_users as zdu
            on s.customer_email = zdu.email
        left join customer_support_tickets_to_date as t
            on s.customer_email = t.customer_email
)

select *
from
    final

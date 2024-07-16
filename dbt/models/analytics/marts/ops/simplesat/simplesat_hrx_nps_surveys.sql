--simplesat_hrx_nps_surveys.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'simplesat',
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

profiles as (
    select
        nps.customer_email,
        iff(tp.role is not null, 'client', 'worker') as survey_profile_type,
        max(iff(tp.role is not null, tp.organization_id, coalesce(aca.organization_id, p.last_organization_id))) as organization_id,
        max(iff(tp.role is not null, tp.profile_id, p.profile_id)) as profile_id,
        max(aca.contract_id) as contract_id
    from
        nps_surveys as nps
        left join {{ ref('int_team_profiles') }} as tp
            on nps.customer_email = lower(tp.email)
        left join {{ ref('int_profile') }} as p
            on nps.customer_email = lower(p.email)
        left join {{ ref('int_all_contracts_activity') }} as aca
            on
                p.profile_id = aca.contractor_profile_id
                and nps.created::date = aca.date
                and aca.is_active = true
    {{ dbt_utils.group_by(n=2) }}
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
        p.profile_id,
        p.organization_id,
        p.contract_id,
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
        s.user_category_based_on_support_tickets_count_to_date,
        s.survey_cohort as survey_cohort_month,
        s.cohort_category,
        p.survey_profile_type,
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
        left join profiles as p
            on s.customer_email = p.customer_email
        left join jira_nps_promoters_to_filter_out as n
            on s.id = n.simplesat_survey_id
        left join base_organization as bo
            on p.organization_id = bo.organization_id
        left join zd_users as zdu
            on s.customer_email = zdu.email
)

select *
from
    final

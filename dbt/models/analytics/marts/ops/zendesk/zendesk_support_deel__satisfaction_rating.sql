--zendesk_support_deel__satisfaction_rating.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk',
    tags = ['zendesk_support']
) }}

with zd_users as (
    select *
    from {{ ref('int_zendesk_support_deel__users') }}
),

intryc_evaluations_questions as (--CTE to get intryc evalations details
    select
        ie.zendesk_ticket_id,
        ie.score,
        ie.completed_at,
        ie.evaluator_name,
        ie.evaluator_email,
        ie.reviewee_name,
        ie.reviewee_email,
        coalesce('<b>Product Comment</b>\n' || ie.evaluation_product_question_comment || '\n\n', '')
        || coalesce('<b>Process Comment</b>\n' || ie.evaluation_process_question_comment || '\n\n', '')
        || coalesce('<b>Infrastructure Comment</b>\n' || ie.evaluation_infra_question_comment || '\n\n', '')
        || coalesce('<b>Knowledge Comment</b>\n' || ie.evaluation_knowledge_question_comment || '\n\n', '')
        || coalesce('<b>QA Comment</b>\n' || ie.evaluation_qa_question_comment, '') as list_qa_flywheel_question_comments,
        listagg(
            '<b>'
            || regexp_replace(ieq.criterion_group, '^[^-]*- ', '')
            || ' - '
            || regexp_replace(ieq.criterion_name, '^[^-]*- ', '')
            || ':</b>\n'
            || ieq.question_comment,
            '\n\n'
        ) within group (order by ieq.evaluation_score_id) as list_of_all_question_comments

    from {{ ref('int_intryc_evaluations') }} as ie
        left join {{ ref('stg_intryc_deel__evaluations_questions_scores') }} as ieq
            on ie.evaluation_id = ieq.evaluation_id
    where ieq.question_comment is not null
    group by all
),

org_chart_relationships as (--CTE to get users TLs details
    select *
    from
        {{ ref('int_deel_hr_deel_org_chart') }}
),

zd_tickets as (
    select
        t.ticket_id,
        t.ticket_linked_organization_id,
        t.escalated_from_ticket_id,
        t.csat_owner_agent_id,
        t.csat_group_id,

        t.csat_source,
        t.csat_agent_email as agent_csat_email,
        t.csat_reason,
        t.csat_group_name as csat_group_assigned_name,
        t.agent_resolution,
        t.other_feedback,
        t.agent_csat_followup,
        t.csat_channel,
        t.csat_enduser_type,
        t.csat_answer1,
        t.csat_answer2,
        t.csat_additional_feedback,
        t.last_group_category_ever,
        t.csat_group_category as csat_group_assigned_category,

        t.agent_csat_score,

        t.is_negative_csat,
        t.is_tagged_cx_dsat_followup_created,
        t.is_tagged_phone_support_dsat_ticket,
        t.is_tagged_dsat,

        t.created_at,
        t.csat_inserted_at,
        t.tag_agent_csat_at
    from {{ ref('int_zendesk_support_deel__tickets') }} as t
),

final as (

    select

        -- IDs
        t.ticket_id,
        t.ticket_linked_organization_id,
        t.escalated_from_ticket_id,
        users.user_id as csat_agent_user_id,

        -- Strings
        t.csat_source,
        t.csat_group_assigned_category,
        users.name as csat_agent_name,
        users.email as csat_agent_email,
        users.support_team_lead as csat_agent_team_lead,
        users.pod_affiliation as csat_agent_pod,
        t.csat_reason,
        t.agent_resolution as csat_agent_resolution,
        t.other_feedback as csat_other_feedback,
        t.agent_csat_followup as csat_agent_csat_followup,
        t.csat_answer1,
        t.csat_answer2,
        t.csat_additional_feedback,
        t.last_group_category_ever,
        org.department as csat_agent_department,
        org.manager_deel_work_email as csat_agent_direct_manager_email,
        org.manager_name as csat_agent_direct_manager_name,
        ieq.evaluator_name as intryc_evaluator_name,
        ieq.evaluator_email as intryc_evaluator_email,
        ieq.reviewee_name as intryc_reviewee_name,
        ieq.reviewee_email as intryc_reviewee_email,
        ieq.list_qa_flywheel_question_comments as intryc_list_qa_flywheel_question_comments,
        ieq.list_of_all_question_comments as intryc__list_of_all_question_comments,


        -- Numerics
        users.user_age as csat_agent_age,
        t.agent_csat_score as csat_scores,
        ieq.score as intryc_evaluation_score,

        -- Booleans
        t.is_tagged_cx_dsat_followup_created,
        t.is_tagged_phone_support_dsat_ticket,
        t.is_tagged_dsat,
        iff(
            t.created_at
            > users.agent_cohort_starting_flag
            ,
            true,
            false
        )
            as csat_agent_cohort_flag,
        t.is_negative_csat as is_negative_csat,


        -- Dates
        users.agent_cohort as csat_agent_cohort,
        users.agent_cohort_starting_flag
            as csat_agent_cohort_starting_flag,
        ieq.completed_at as intryc_evaluation_date,


        -- Timestamps
        t.csat_inserted_at

    -- Semi-structured data


    from
        zd_tickets as t
        left join zd_users as users
            on t.csat_owner_agent_id = users.user_id
        left join org_chart_relationships as org
            on users.email = org.deel_work_email
        left join intryc_evaluations_questions as ieq
            on t.ticket_id = ieq.zendesk_ticket_id

    where t.csat_source is not null and t.agent_csat_score is not null
)

select distinct
    f.* exclude csat_scores,
    f.csat_scores as csat_score,
    remediation_ticket.ticket_id as dsat_remediation_ticket_id,
    remediation_ticket.created_at as dsat_remediation_created_at,
    remediation_ticket.agent_csat_score as dsat_followup_new_csat_score,
    iff(
        remediation_ticket.agent_csat_score in ('4', '5')
        and f.is_tagged_cx_dsat_followup_created = true and remediation_ticket.is_tagged_dsat = true,
        true, false
    ) as is_dsat_remediated_in_followup,
    iff(f.csat_scores in ('4', '5') and f.is_tagged_dsat = true, true, false) as is_successfull_dsat_followup_remediation

from
    final as f
    left join zd_tickets as remediation_ticket
        on
            f.ticket_id = remediation_ticket.escalated_from_ticket_id
            and remediation_ticket.is_tagged_dsat = true

-- qualify used to only select the latest dsat ticket escalation. Sometimes there are more than more and this would cause duplicates without the qualify clause
qualify
    row_number() over (partition by f.ticket_id order by remediation_ticket.created_at desc) = 1

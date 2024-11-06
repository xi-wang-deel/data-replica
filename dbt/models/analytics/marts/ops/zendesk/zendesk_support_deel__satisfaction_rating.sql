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

zd_tickets as (
    select
        ticket_id,
        ticket_linked_organization_id,
        escalated_from_ticket_id,
        csat_owner_agent_id,
        csat_group_id,

        csat_source,
        csat_agent_email as agent_csat_email,
        csat_reason,
        csat_group_name as csat_group_assigned_name,
        agent_resolution,
        other_feedback,
        agent_csat_followup,
        csat_channel,
        csat_enduser_type,
        csat_answer1,
        csat_answer2,
        csat_additional_feedback,
        last_group_category_ever,
        csat_group_category as csat_group_assigned_category,
        is_negative_csat,

        agent_csat_score,

        is_tagged_cx_dsat_followup_created,
        is_tagged_phone_support_dsat_ticket,
        is_tagged_dsat,

        created_at,
        csat_inserted_at,
        tag_agent_csat_at
    from {{ ref('int_zendesk_support_deel__tickets') }}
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

        -- Numerics
        users.user_age as csat_agent_age,
        t.agent_csat_score as csat_scores,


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


        -- Timestamps
        t.csat_inserted_at

    -- Semi-structured data


    from
        zd_tickets as t
        left join zd_users as users
            on t.csat_owner_agent_id = users.user_id

    where t.csat_source is not null and t.agent_csat_score is not null
)

select distinct
    f.* exclude csat_scores,
    f.csat_scores as csat_score,
    remediation_ticket.csat_scores as dsat_followup_new_csat_score,
    iff(
        remediation_ticket.csat_scores in ('4', '5')
        and f.is_tagged_cx_dsat_followup_created = true and remediation_ticket.is_tagged_dsat = true,
        true, false
    ) as is_dsat_remediated_in_followup,
    iff(f.csat_scores in ('4', '5') and f.is_tagged_dsat = true, true, false) as is_successfull_dsat_followup_remediation

from
    final as f
    left join final as remediation_ticket
        on
            f.ticket_id = remediation_ticket.escalated_from_ticket_id
            and remediation_ticket.is_tagged_dsat = true

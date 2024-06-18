--zendesk_support_deel__satisfaction_rating.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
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
        created_at,
        agent_csat_score,
        agent_resolution,
        other_feedback,
        csat_answer1,
        csat_answer2,
        csat_additional_feedback,
        tag_agent_csat_at,
        last_group_category_ever,
        escalated_from_ticket_id,
        is_tagged_cx_dsat_followup_created,
        is_tagged_phone_support_dsat_ticket,
        is_tagged_dsat
    from {{ ref('int_zendesk_support_deel__tickets') }}
),

simplesat_cx_csat_events as (
    select *
    from {{ ref('int_simplesat__cx_csat_surveys') }}
),

simplesat_hrx_csat_events as (
    select *
    from {{ ref('int_simplesat__hrx_csat_surveys') }}
),

cohere_csat_events as (
    select *
    from {{ ref('int_heap_cohere_deel__csat_events') }}
),

amplitude_csat_events as (
    select *
    from {{ ref('int_amplitude_cohere_deel__csat_events') }}
),

tickets_field_history_base as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_field_history_rf') }}
    where
        field_name in ('Agent CSAT Score', 'Agent CSAT Followup', 'CSAT Issue Type', 'Negative CSAT')
        and field_value_raw != ''
),

zd_tickets_field_history as (
    select
        tfh.ticket_id,
        tfh.field_updated_at,
        last_value(iff(tfh.field_name = 'Agent CSAT Score', tfh.assigned_group_category, null) ignore nulls)
            over (partition by tfh.ticket_id order by tfh.field_updated_at, tfh.field_value rows between unbounded preceding and current row)
            as csat_group_assigned_category,
        last_value(iff(tfh.field_name = 'Agent CSAT Score', u.email, null) ignore nulls)
            over (partition by tfh.ticket_id order by tfh.field_updated_at, tfh.field_value rows between unbounded preceding and current row)
            as csat_agent_email,
        last_value(iff(tfh.field_name = 'Agent CSAT Score', tfh.field_value, null) ignore nulls)
            over (partition by tfh.ticket_id order by tfh.field_updated_at, tfh.field_value rows between unbounded preceding and current row)
            as csat_score,
        last_value(iff(tfh.field_name = 'Agent CSAT Followup', tfh.field_value_raw, null) ignore nulls)
            over (partition by tfh.ticket_id order by tfh.field_updated_at, tfh.field_value rows between unbounded preceding and current row)
            as csat_agent_csat_followup,
        last_value(iff(tfh.field_name = 'CSAT Issue Type', tfh.field_value, null) ignore nulls)
            over (partition by tfh.ticket_id order by tfh.field_updated_at, tfh.field_value rows between unbounded preceding and current row)
            as csat_reason,
        last_value(iff(tfh.field_name = 'Negative CSAT', tfh.field_value, null) ignore nulls)
            over (partition by tfh.ticket_id order by tfh.field_updated_at, tfh.field_value rows between unbounded preceding and current row)
            as is_negative_csat

    from
        tickets_field_history_base as tfh
        left join zd_users as u
            on tfh.assigned_user_id = u.user_id
--     where
--         tfh.field_name in (
--             'Agent Owning CSAT',
--             'Agent CSAT Score',
--             'Agent CSAT Followup',
--             'Negative CSAT',
--             'CSAT Issue Type'
--         )
--         and tfh.value != ''
),

field_history_filtered_csats as (
    select *
    from
        zd_tickets_field_history
    where csat_score is not null
    qualify row_number() over (partition by ticket_id order by field_updated_at desc) = 1
),

final as (

    select

        -- IDs
        t.ticket_id,
        t.ticket_linked_organization_id,
        t.escalated_from_ticket_id,
        coalesce(history_l1_csats.csat_group_assigned_category, history_l2_csats.csat_group_assigned_category) as csat_group_assigned_category,

        -- Strings
        case
            when
                coalesce(
                    cohere_l1_csat.csat_status, amplitude_l1_csat.csat_status, cohere_l2_csat.csat_status, amplitude_l2_csat.csat_status
                ) is not null
                then 'Cohere'
            when coalesce(simplesat_l1_csat.agent_csat_score, simplesat_l2_csat.agent_csat_score) is not null then 'Simplesat'
            when t.agent_csat_score is not null then 'Zendesk'
        end as csat_source,

        l1_users.name as l1_csat_agent_name,
        l2_users.email as l1_csat_agent_email,
        l1_users.support_team_lead as l1_csat_agent_team_lead,
        l1_users.pod_affiliation as l1_csat_agent_pod,
        coalesce(cohere_l1_csat.csat_reason, amplitude_l1_csat.csat_reason, simplesat_l1_csat.agent_csat_reason, history_l1_csats.csat_reason)
            as l1_csat_reason,
        coalesce(simplesat_l1_csat.agent_resolution, t.agent_resolution) as l1_csat_agent_resolution,
        coalesce(
            cohere_l1_csat.csat_other_feedback, amplitude_l1_csat.csat_other_feedback, simplesat_l1_csat.other_feedback, t.other_feedback
        ) as l1_csat_other_feedback,
        coalesce(
            cohere_l1_csat.csat_followup_answer,
            amplitude_l1_csat.csat_followup_answer,
            simplesat_l1_csat.follow_up_answer,
            history_l1_csats.csat_agent_csat_followup
        )
            as l1_csat_agent_csat_followup,
        t.csat_answer1,
        t.csat_answer2,
        t.csat_additional_feedback,

        coalesce(
            cohere_l2_csat.csat_followup_answer,
            amplitude_l2_csat.csat_followup_answer,
            simplesat_l1_csat.follow_up_answer,
            history_l2_csats.csat_agent_csat_followup
        )
            as l2_csat_follow_up_answer,
        coalesce(l2_users.name, simplesat_l2_csat.ticket_team_member_name) as l2_csat_agent_name,
        coalesce(l2_users.email, simplesat_l2_csat.ticket_team_member_email) as l2_csat_agent_email,

        -- Numerics
        l1_users.user_age as l1_csat_agent_age,
        coalesce(history_l1_csats.csat_score, cohere_l1_csat.csat_score, amplitude_l1_csat.csat_score, simplesat_l1_csat.agent_csat_score)::int
            as l1_csat_score,
        coalesce(history_l2_csats.csat_score, cohere_l2_csat.csat_score, amplitude_l2_csat.csat_score, simplesat_l2_csat.agent_csat_score)::int
            as l2_csat_score,


        -- Booleans
        t.is_tagged_cx_dsat_followup_created,
        t.is_tagged_phone_support_dsat_ticket,
        t.is_tagged_dsat,
        iff(
            t.created_at
            > l1_users.agent_cohort_starting_flag
            ,
            true,
            false
        )
            as l1_csat_agent_cohort_flag,
        coalesce(history_l1_csats.is_negative_csat, history_l2_csats.is_negative_csat) as is_negative_csat,


        -- Dates
        l1_users.agent_cohort as l1_csat_agent_cohort,
        l1_users.agent_cohort_starting_flag
            as l1_csat_agent_cohort_starting_flag,


        -- Timestamps
        iff(
            l1_csat_score is not null,
            coalesce(t.tag_agent_csat_at, cohere_l1_csat.created_at, amplitude_l1_csat.created_at),
            null
        ) as l1_csat_inserted_at,

        iff(
            l2_csat_score is not null,
            coalesce(t.tag_agent_csat_at, cohere_l2_csat.created_at, amplitude_l2_csat.created_at, simplesat_l2_csat.survey_created_at),
            null
        )
            as l2_csat_inserted_at

    -- Semi-structured data


    from
        zd_tickets as t
        left join simplesat_cx_csat_events as simplesat_l1_csat
            on t.ticket_id::string = simplesat_l1_csat.external_id::string
        left join simplesat_hrx_csat_events as simplesat_l2_csat
            on t.ticket_id::string = simplesat_l2_csat.external_id::string
        left join field_history_filtered_csats as history_l1_csats
            on
                t.ticket_id = history_l1_csats.ticket_id
                and (
                    history_l1_csats.csat_group_assigned_category in ('L1 Support', 'L2 Support')
                    or t.last_group_category_ever in ('L1 Support', 'L2 Support')
                )
        left join field_history_filtered_csats as history_l2_csats
            on
                t.ticket_id = history_l2_csats.ticket_id
                and (
                    history_l2_csats.csat_group_assigned_category not in ('L1 Support', 'L2 Support')
                    or t.last_group_category_ever not in ('L1 Support', 'L2 Support')
                )
        left join cohere_csat_events as cohere_l1_csat
            on
                t.ticket_id = cohere_l1_csat.zendesk_ticket_id
                and cohere_l1_csat.csat_category = 'cx'
                and history_l2_csats.csat_score is null
        left join amplitude_csat_events as amplitude_l1_csat
            on
                t.ticket_id = amplitude_l1_csat.zendesk_ticket_id
                and amplitude_l1_csat.csat_category = 'cx'
                and history_l2_csats.csat_score is null
        left join cohere_csat_events as cohere_l2_csat
            on
                t.ticket_id = cohere_l2_csat.zendesk_ticket_id
                and cohere_l2_csat.csat_category = 'hrx'
                and history_l2_csats.csat_score is null
        left join amplitude_csat_events as amplitude_l2_csat
            on
                t.ticket_id = amplitude_l2_csat.zendesk_ticket_id
                and amplitude_l2_csat.csat_category = 'hrx'
                and history_l2_csats.csat_score is null
        left join zd_users as l1_users
            on
                coalesce(
                    cohere_l1_csat.agent_email,
                    amplitude_l1_csat.agent_email,
                    simplesat_l1_csat.ticket_team_member_email,
                    history_l1_csats.csat_agent_email
                )
                = l1_users.email
        left join zd_users as l2_users
            on
                coalesce(
                    cohere_l2_csat.agent_email,
                    amplitude_l2_csat.agent_email,
                    simplesat_l2_csat.ticket_team_member_email,
                    history_l2_csats.csat_agent_email
                )
                = l2_users.email
    where csat_source is not null and coalesce(l1_csat_score, l2_csat_score) is not null
)

select distinct
    f.*,
    remediation_ticket.l1_csat_score as dsat_followup_new_csat_score,
    iff(
        remediation_ticket.l1_csat_score in ('4', '5')
        and f.is_tagged_cx_dsat_followup_created = true and remediation_ticket.is_tagged_dsat = true,
        true, false
    ) as is_dsat_remediated_in_followup,
    iff(f.l1_csat_score in ('4', '5') and f.is_tagged_dsat = true, true, false) as is_successfull_dsat_followup_remediation

from
    final as f
    left join final as remediation_ticket
        on
            f.ticket_id = remediation_ticket.escalated_from_ticket_id
            and remediation_ticket.is_tagged_dsat = true

-- stg_zendesk_support_deel__tickets.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

{% set my_seed_channel_mapping_query %}
 select via_channel, via_channel_category, sql_key from {{ ref('stg_google_sheets_deel__zendesk_manual_mappings_channels') }}
{% endset %}

{% set results_channels = run_query(my_seed_channel_mapping_query) %}
{% if execute %}
    {% set results_mapping_channels = results_channels.rows.values() %}
{% else %}
        {% set results_mapping_channels = [] %}
    {% endif %}

{% set my_seed_ops_program_mapping_query %}
 select core_ops_program, sql_key from {{ ref('stg_google_sheets_deel__zendesk_manual_mappings_core_ops_programs') }}
{% endset %}

{% set results_ops_programs = run_query(my_seed_ops_program_mapping_query) %}
{% if execute %}
    {% set results_mapping_ops_programs = results_ops_programs.rows.values() %}
{% else %}
        {% set results_mapping_ops_programs = [] %}
    {% endif %}


with tickets as (
    select *
    from {{ source('zendesk_support', 'ticket') }}
),

tickets_tags as (
    select
        ticket_id,
        case
            when tag in ('phone_support_ticket') then 'phone_support_ticket'
            when tag in ('scheduled_call') then 'scheduled_call'
            when tag in ('client_node_slack_ticket') then 'client_node_slack_ticket'
        end as tag

    from {{ source('zendesk_support', 'ticket_tag') }}
    where tag in ('phone_support_ticket', 'scheduled_call', 'client_node_slack_ticket')
),

channel_mappings as (
    select
        id,
        case
            {% for row in results_mapping_channels %}
                when {{ row[2] }} then {{ row[0] }}
                {% if not loop.last %}
                {% else %}
                    else via_channel
                {% endif %}
            {% endfor %}
        end as via_channel,
        case
            {% for row in results_mapping_channels %}
                when {{ row[2] }} then {{ row[1] }}
                {% if not loop.last %}
                {% else %}
                    else via_channel
                {% endif %}
            {% endfor %}
        end as via_channel_category
    from
        tickets
        left join tickets_tags
            on tickets.id = tickets_tags.ticket_id

),

final as (
    select

        -- IDs
        tic.id as ticket_id,
        tic.assignee_id,
        tic.brand_id,
        tic.external_id,
        tic.forum_topic_id,
        tic.group_id,
        tic.organization_id,
        tic.requester_id,
        tic.problem_id,
        tic.submitter_id,
        tic.ticket_form_id,
        tic.via_source_from_id,
        tic.custom_sunshine_user_id,
        tic.custom_sunshine_conversation_id,
        tic.custom_ex_escalated_ticket,
        tic.custom_ticket_escalated_from,
        tic.custom_fin_crime_escalated_ticket,
        tic.custom_payroll_escalated_ticket,
        tic.custom_legal_escalated_ticket,
        tic.custom_mobility_escalated_ticket,
        tic.custom_global_payroll_escalated_ticket,
        tic.custom_escalator_id,
        tic.custom_side_ticket_id,

        -- Strings
        tic.description,
        tic.priority,
        tic.recipient,
        tic.status,
        tic.subject,
        tic.type,
        tic.url,
        b.via_channel,
        b.via_channel_category,
        tic.via_source_from_title,
        tic.via_source_rel,
        tic.custom_root_cause_employee_experience_,
        tic.custom_root_cause_support,
        tic.custom_role,
        tic.custom_issue_type,
        tic.custom_manual_kyc_root_cause,
        tic.custom_country,
        tic.custom_new_kyc_request_root_cause,
        tic.custom_employee_country,
        split_part(tic.custom_employee_country_enterprise_, '_clone', 1) as custom_employee_country_enterprise,
        tic.custom_support_internal_help_request_type,
        tic.custom_team as opening_team_identity,
        tic.custom_what_is_your_request_or_inquiry_related_to_,
        tic.custom_what_is_the_target_pod_ as what_is_the_target_pod,
        tic.custom_why_did_the_user_reach_out,
        tic.custom_agent_owning_csat_id,
        tic.custom_agent_owning_csat,
        tic.custom_csat_reason,
        tic.custom_agent_resolution,
        tic.custom_other_feedback,
        tic.custom_agent_csat_followup,
        iff(split_part(tic.custom_agent_csat_score, 'agent_csat_', 2) = '', null, split_part(tic.custom_agent_csat_score, 'agent_csat_', 2))
            as custom_agent_csat_score,
        tic.custom_deel_cs_csat_score,
        tic.custom_agent_empathy_score,
        tic.custom_csat_answer_1 as csat_answer1,
        tic.custom_csat_answer_2 as csat_answer2,
        tic.custom_csat_additional_feedback as csat_additional_feedback,
        tic.custom_domain,
        tic.custom_product_team,
        tic.custom_internal_help_reason,
        tic.custom_why_sla_missed_ as custom_why_sla_missed,
        case
            when tic.custom_how_easy_difficult_was_this_to_handle_ = 'ticket_very_easy' then '1 - very easy'
            when tic.custom_how_easy_difficult_was_this_to_handle_ = 'ticket_easy' then '2 - easy'
            when tic.custom_how_easy_difficult_was_this_to_handle_ = 'ticket_neutral' then '3 - neutral'
            when tic.custom_how_easy_difficult_was_this_to_handle_ = 'ticket_difficult' then '4 - difficult'
            when tic.custom_how_easy_difficult_was_this_to_handle_ = 'ticket_very_difficult' then '5 - very difficult'
        end as custom_how_easy_difficult_was_this_to_handle,
        tic.custom_agent_feedback,
        case
            when tic.custom_is_there_a_relevant_open_deel_article_ = 'open_deel_used_yes' then 'Yes'
            when tic.custom_is_there_a_relevant_open_deel_article_ = 'open_deel_used_no' then 'No'
        end as custom_is_there_a_relevant_open_deel_article,
        case
            when tic.custom_is_the_relevant_information_available_in_open_deel_ = 'open_deel_used_yes' then 'Yes'
            when tic.custom_is_the_relevant_information_available_in_open_deel_ = 'open_deel_used_no' then 'No'
            when
                tic.custom_is_the_relevant_information_available_in_open_deel_ = 'open_deel_used_yes_but_needs_improvement'
                then 'Yes, but needs improvement'
            when
                tic.custom_is_the_relevant_information_available_in_open_deel_ = 'open_deel_used_no_but_available_in_slack'
                then 'No, but available in Slack'
        end as custom_is_the_relevant_information_available_in_open_deel,
        case
            when tic.custom_would_you_suggest_adding_it_in_open_deel_ = 'yes_knowledgebase_impact' then 'Yes'
            when tic.custom_would_you_suggest_adding_it_in_open_deel_ = 'no_knowledgebase_impact' then 'No'
        end as custom_would_you_suggest_adding_it_in_open_deel,
        tic.custom_link_to_open_deel_article_used,
        case
            when tic.custom_was_screen_sharing_used_ = 'open_replay_yes' then 'Yes'
            when tic.custom_was_screen_sharing_used_ = 'open_replay_no' then 'No'
        end as custom_was_screen_sharing_used,
        case
            when extract('minute', tic.created_at) >= 30 then time(date_trunc('hour', tic.created_at)) + interval '30 minute'
            else time(date_trunc('hour', tic.created_at))
        end as created_half_interval,
        case
            when datediff('day', tic.created_at, current_date()) > 30 then ' 30 days +'
            else to_char(tic.created_at, 'yyyy-mm-dd')
        end as created_date_category,
        coalesce(
            tic.custom_ex_escalated_ticket, tic.custom_fin_crime_escalated_ticket, tic.custom_payroll_escalated_ticket,
            tic.custom_payroll_escalated_ticket, tic.custom_legal_escalated_ticket, tic.custom_mobility_escalated_ticket,
            tic.custom_ticket_escalated_from
        ) as escalated_side_ticket,
        case
            {% for row in results_mapping_ops_programs %}
                when {{ row[1] }} then {{ row[0] }}
            {% else %}
                null
            {% endfor %}
        end as core_ops_program,
        tic.custom_timezone,
        tic.custom_destination_country,
        tic.custom_incident_type as incident_type,
        tic.custom_reason_for_incident_action as reason_for_incident_and_action,
        tic.custom_incident_comment as incident_comment,
        tic.custom_what_action_is_required_from_payroll_ as what_action_is_required_from_payroll,
        tic.custom_please_choose_the_stakeholder as choose_the_stakeholder,
        tic.custom_ai_sentiment as ai_sentiment,
        tic.custom_ai_sentiment_reasoning as ai_sentiment_reasoning,
        tic.custom_ai_summary as ai_summary,
        tic.custom_reason_for_fast_lane as reason_for_fast_lane,
        nullif(tic.custom_vensure_issue_reporter_name_and_department, '') as vensure_issue_reporter_name_and_department,
        nullif(tic.custom_vensure_escalation_topic, '') as vensure_escalation_topic,
        nullif(tic.custom_vensure_issue_urgency, '') as vensure_issue_urgency,
        iff(tic.custom_is_this_a_long_process_ = false, null, tic.custom_long_process) as manual_long_process_category,

        -- Numerics
        tic.custom_ai_sentiment_comment_count as ai_sentiment_comment_count,

        -- Booleans
        tic.allow_channelback as is_allow_channelback,
        tic.has_incidents,
        tic.is_public,
        tic.custom_jira_active_ as is_custom_jira_active_,
        tic.custom_manager_involved as was_manager_involved,
        tic.custom_manager_reviewed as has_manager_reviewed,
        tic.custom_is_this_a_long_process_ as is_this_a_long_process,
        case
            when tic.custom_is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment_ = 'potential_payroll_qa_error' then 'Yes'
            when tic.custom_is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment_ = 'no_potential_payroll_qa_error' then 'No'
            when tic.custom_is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment_ = '' then null
        end as is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment,

        -- Dates

        -- Timestamps
        tic.created_at,
        tic.due_at,
        tic.updated_at

        -- Semi-structured data

    from tickets as tic
        left join channel_mappings as b
            on tic.id = b.id

)

select *
from final

-- base_zendesk_support_deel__tickets.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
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

{% set spam_rc_list =
    (
    'other__random/spam__random/spam',
    'l1_voicemail__spam',
    'platform__account_log_in__2fa__authenticator_app',
    'other__duplicate_conversation__duplicate_conversation',
    'other__l1_voicemail_spam',
    'other__random/spam')
%}

with tickets as (
    select *
    from {{ ref('stg_zendesk_support_deel__tickets') }}
),

legacy_root_cause_mapping as (
    /*
    This CTE brings in a the old mapping model for tickets created before 30th october 2024.
    The model is filtered to only keep tickets BEFORE this date.
    This is to avoid making historical changes to more recent tickets.
    This legacy model should not be referenced anywhere else
    */
    select *
    from {{ ref('int_zendesk_support_deel__legacy_ticket_root_causes') }}
),

root_causes_custom_mappings as (
    select *
    from {{ ref('stg_zendesk_support_deel__root_causes_custom_object_mapping') }}
),

ai_root_causes as (
    select *
    from {{ ref('stg_data_science_deel__ai_root_cause') }}
),

field_option as (
    select fo.*
    from {{ ref('stg_zendesk_support_deel__tickets_field_option') }} as fo
    where
        fo.value like '%_product_team'
        or fo.value like '%_domain'
),

business_unit_zendesk_mapping as (
    select *
    from {{ ref('business_unit_zendesk_mapping') }}
),

tickets_tags as ( --CTE to filter out the tags used to identify the custom channels
    select
        ticket_id,
        listagg(tag, ', ') within group (order by tag) as tag
    from {{ ref('stg_zendesk_support_deel__tickets_tag') }}
    where
        tag in (
            'phone_support_ticket',
            'scheduled_call',
            'client_node_slack_ticket',
            'instant_calcom_call',
            'client_pod_2_incoming_call',
            'client_pod_1_incoming_call'
        )--noqa
    group by 1
),

brands as (
    select * from {{ ref('stg_zendesk_support_deel__brands') }}
),

ticket_form as (
    select *
    from {{ ref('stg_zendesk_support_deel__tickets_form_history') }}
    qualify row_number() over (partition by form_id order by created_at asc) = 1
),

sf_tier as (
    select
        sft.ticket_id,
        listagg(distinct sft.value, ', ') within group (order by sft.value) as sf_tier
    from
        {{ ref('stg_zendesk_support_deel__tickets_field_sf_customer_tier') }} as sft
    group by 1
),

sf_team_size as (
    select
        sfz.ticket_id,
        listagg(distinct sfz.value, ', ') within group (order by sfz.value) as sf_team_size
    from
        {{ ref('stg_zendesk_support_deel__tickets_field_sf_team_size_category') }} as sfz
    group by 1
),

zd_profile_type as (
    select
        pt.ticket_id,
        listagg(distinct split_part(pt.value, '_', 1), ', ') within group (order by split_part(pt.value, '_', 1)) as zd_profile_type
    from
        {{ ref('stg_zendesk_support_deel__tickets_field_profile_type') }} as pt
    group by 1
),

admin_tag as (
    select
        atg.ticket_id,
        listagg(distinct atg.value, ', ') within group (order by atg.value) as admin_tag
    from
        {{ ref('stg_zendesk_support_deel__tickets_field_admin_tag') }} as atg
    group by 1
),

all_tags_aggregated as (
    select
        tg.ticket_id,
        listagg(distinct tg.tag, ', ') within group (order by tg.tag) as all_tags_aggregated
    from
        {{ ref('stg_zendesk_support_deel__tickets_tag') }} as tg
    group by 1
),

organizations as (
    select *
    from {{ ref('stg_zendesk_support_deel__organizations') }}
),

first_comment_type as (
    select
        ticket_id,
        is_public,
        regexp_replace(
            regexp_substr(
                body,
                'https://admin\\.deel\\.network/contracts/[a-zA-Z0-9_-]+/(overview|details)'
            ),
            'https://admin\\.deel\\.network/contracts/|/(overview|details)',
            ''
        ) as payroll_affected_employee_contract_oid
    from {{ ref('stg_zendesk_support_deel__tickets_comments') }}
    qualify row_number() over (partition by ticket_id order by created) = 1
),

channel_mappings as (
/* --noqa
    This CTE creates a mapping for ticket channels based on a google sheet
    */
    select
        tickets.ticket_id,
        case
            {% for row in results_mapping_channels %}
                when {{ row[2] }} then {{ row[0] }}
                {% if not loop.last %}
                {% else %}
                    else tickets.via_channel
                {% endif %}
            {% endfor %}
        end as via_channel,
        case
            {% for row in results_mapping_channels %}
                when {{ row[2] }} then {{ row[1] }}
                {% if not loop.last %}
                {% else %}
                    else tickets.via_channel
                {% endif %}
            {% endfor %}
        end as via_channel_category
    from
        tickets
        left join tickets_tags
            on tickets.ticket_id = tickets_tags.ticket_id

),

domain_product_team_matching as (
    select
        rc.root_cause_raw_name,
        rc.root_cause_display_name,
        domain.name as domain_label,
        product_team.name as product_team_label,
        rc.product_vertical_label
    --         rc.business_unit, add these back once added to the root cause table
    --         rc.primary_product_code

    from
        root_causes_custom_mappings as rc
        left join field_option as domain
            on rc.formatted_domain = lower(domain.name)
        left join field_option as product_team
            on rc.formatted_product_team = lower(product_team.name)
    group by all
),

final as (
    select

        -- IDs
        tickets.ticket_id,
        tickets.assignee_id,
        tickets.brand_id,
        tickets.external_id,
        tickets.forum_topic_id,
        tickets.group_id,
        tickets.organization_id,
        tickets.requester_id,
        tickets.problem_id,
        tickets.submitter_id,
        tickets.ticket_form_id,
        tickets.via_source_from_id,
        tickets.sunshine_user_id,
        tickets.sunshine_conversation_id,
        tickets.ex_escalated_ticket_id,
        tickets.escalated_from_ticket_id,
        tickets.transferred_from_ticket_id,
        tickets.follow_up_from_ticket_id,
        tickets.fin_crime_escalated_ticket_id,
        tickets.payroll_escalated_ticket_id,
        tickets.legal_escalated_ticket_id,
        tickets.mobility_escalated_ticket_id,
        tickets.global_payroll_escalated_ticket_id,
        tickets.escalator_user_id,
        tickets.side_ticket_id,
        tickets.deel_ai_conversation_id,
        tickets.zowie_conversation_id,
        tickets.escalated_side_ticket_id,

        -- Strings
        tickets.description,
        tickets.priority,
        tickets.recipient_email,
        tickets.status,
        tickets.subject,
        tickets.type,
        tickets.url,
        channel.via_channel,
        tickets.via_channel as via_channel_raw,
        channel.via_channel_category,
        tickets.via_source_from_title,
        tickets.relationship_to_source,
        tickets.root_cause_employee_experience,
        tickets.custom_root_cause_support,
        tickets.root_cause_selector_app,
        tickets.user_role_in_admin,
        tickets.issue_type,
        tickets.manual_kyc_root_cause,
        tickets.requester_country,
        tickets.new_kyc_request_root_cause,
        tickets.employee_country,
        tickets.employee_country_enterprise,
        tickets.support_internal_help_request_type,
        tickets.opening_team_identity,
        tickets.what_is_your_request_or_inquiry_related_to,
        tickets.what_is_the_target_pod,
        tickets.why_did_the_user_reach_out,
        tickets.csat_owner_agent_id,
        tickets.csat_owner_agent_name,
        tickets.csat_reason,
        tickets.agent_resolution,
        tickets.other_feedback,
        tickets.agent_csat_followup,
        tickets.agent_csat_score,
        tickets.deel_cs_csat_score,
        tickets.agent_empathy_score,
        tickets.csat_answer1,
        tickets.csat_answer2,
        tickets.csat_additional_feedback,
        coalesce(legacy_rc.legacy_custom_domain, cm.domain_label) as custom_domain, -- coalesce takes legacy values from before 30th October 2024
        coalesce(legacy_rc.legacy_custom_product_team, cm.product_team_label) as custom_product_team, -- coalesce takes legacy values from before 30th October 2024
        coalesce(buzm.business_unit, 'no_business_unit_attributed') as business_unit, -- will update these to the lines below once columns are added to root cause table
        coalesce(buzm.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        --         coalesce(legacy_rc.business_unit, cm.business_unit, 'no_business_unit_attributed') as business_unit, -- used for core modeling
        --         coalesce(legacy_rc.primary_product_code, cm.primary_product_code, 'no_primary_product_attributed') as primary_product_code, -- used for core modeling
        coalesce(legacy_rc.root_cause_team, cm.product_vertical_label) as product_vertical,

        --temp for comparison between original RC field & Root Cause Selector app
        cm1.domain_label as custom_domain_selector_app,
        cm1.product_team_label as custom_product_team_selector_app,
        cm1.product_vertical_label as product_vertical_selector_app,

        tickets.internal_help_reason,
        tickets.why_sla_missed,
        tickets.how_easy_difficult_was_this_to_handle,
        tickets.agent_feedback,
        tickets.what_is_the_issue_about_techops,
        tickets.explain_the_core_issue_reported_techops,
        tickets.od_article_efficiency,
        tickets.is_there_a_relevant_open_deel_article,
        tickets.is_the_relevant_information_available_in_open_deel,
        tickets.would_you_suggest_adding_it_in_open_deel,
        tickets.link_to_open_deel_article_used,
        tickets.was_screen_sharing_used,
        tickets.created_half_interval,
        tickets.created_date_category,
        tickets.timezone,
        tickets.destination_country,
        tickets.incident_type,
        tickets.reason_for_incident_and_action,
        tickets.incident_comment,
        tickets.what_action_is_required_from_payroll,
        tickets.choose_the_stakeholder,
        tickets.ai_sentiment,
        tickets.ai_sentiment_reasoning,
        tickets.ai_summary,
        tickets.vensure_issue_reporter_name_and_department,
        tickets.vensure_escalation_topic,
        tickets.vensure_issue_urgency,
        tickets.manual_long_process_category,
        tickets.reason_for_fast_lane,
        tickets.proactive_call_rejection_reason,
        tickets.proactive_call_rejection_reason_other,
        tickets.credit_control_reason,
        tickets.long_process_tracker_status,
        tickets.long_process_workbench_tracker_value,
        tickets.long_process_sla_business_days,
        tickets.hofy_product_area,
        tickets.g2n_was_the_variance_report_used,
        tickets.g2n_why_do_we_still_need_to_escalate,
        tickets.g2n_what_was_the_reason_provided,
        tickets.g2n_have_you_been_overpaid_or_underpaid,
        tickets.escalation_decline_reason,
        tickets.outbound_inbound,
        tickets.escalation_macro_type,
        tickets.fintech_escalation_type,

        airc.ai_root_cause,
        cm2.domain_label as ai_domain,
        cm2.product_team_label as ai_product_team,
        cm2.product_vertical_label as ai_product_vertical,

        sft.sf_tier,
        sfz.sf_team_size,

        b.name as brand_name,

        profile_type.zd_profile_type,

        admin_tag.admin_tag,

        all_tags.all_tags_aggregated,

        ticket_form.name as form_name,

        o.name as organization_name,

        -- Numerics
        tickets.ai_sentiment_comment_count,
        tickets.seconds_spent_on_last_ticket_update,
        tickets.total_seconds_spent_on_ticket,

        -- Booleans
        tickets.is_allow_channelback,
        tickets.has_incidents,
        tickets.is_public,
        tickets.is_jira_active,
        tickets.was_manager_involved,
        tickets.has_manager_reviewed,
        tickets.is_this_a_long_process,
        tickets.ai_urgency_check,
        tickets.ai_urgency_comment_posted,
        tickets.ai_urgency_detector_flow,
        tickets.is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment,
        tickets.can_be_handled_by_the_support_team,
        tickets.is_long_process_workbench_link_valid,
        b.is_active as brand_is_active,
        b.is_default as brand_is_default,
        (coalesce(tickets.custom_root_cause_support, '') in {{ spam_rc_list }}) as is_spam_root_cause,
        c.is_public as first_comment_is_public,
        c.payroll_affected_employee_contract_oid,

        -- Dates

        -- Timestamps
        tickets.created_at,
        tickets.due_at,
        tickets.updated_at

        -- Semi-structured data

    from
        tickets
        left join domain_product_team_matching as cm
            on tickets.custom_root_cause_support = cm.root_cause_raw_name
        left join domain_product_team_matching as cm1
            on tickets.root_cause_selector_app = cm1.root_cause_raw_name
        left join channel_mappings as channel
            on tickets.ticket_id = channel.ticket_id
        left join sf_tier as sft
            on tickets.ticket_id = sft.ticket_id
        left join sf_team_size as sfz
            on tickets.ticket_id = sfz.ticket_id
        left join brands as b
            on tickets.brand_id = b.brand_id
        left join zd_profile_type as profile_type
            on tickets.ticket_id = profile_type.ticket_id
        left join admin_tag
            on tickets.ticket_id = admin_tag.ticket_id
        left join all_tags_aggregated as all_tags
            on tickets.ticket_id = all_tags.ticket_id
        left join ticket_form
            on tickets.ticket_form_id = ticket_form.form_id
        left join business_unit_zendesk_mapping as buzm
            on tickets.custom_product_team = buzm.custom_product_team
        left join legacy_root_cause_mapping as legacy_rc -- relevant only for ticket before 39th Oct 2024
            on tickets.ticket_id = legacy_rc.ticket_id
        left join ai_root_causes as airc
            on tickets.ticket_id = airc.ticket_id
        left join domain_product_team_matching as cm2
            on airc.ai_root_cause = cm2.root_cause_raw_name
        left join organizations as o
            on tickets.organization_id = o.organization_id
        left join first_comment_type as c
            on tickets.ticket_id = c.ticket_id

    -- removes duplicates due to sunshine error --noqa
    where contains(all_tags.all_tags_aggregated, 'sunshine_error1201') = false --noqa
        and tickets.status != 'deleted'

)

select *
from final

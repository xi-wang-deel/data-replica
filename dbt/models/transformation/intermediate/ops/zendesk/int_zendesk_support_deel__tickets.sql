-- int_zendesk_support_deel__tickets

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

-- https://letsdeel.atlassian.net/servicedesk/customer/portal/1076/CXAA-6110
-- https://letsdeel.atlassian.net/servicedesk/customer/portal/1076/CXAA-6283
{% set outbound_subject_list = (
    '%Deel Withdrawal Issue%',
    '%Important - Overdue Payment for Deel Advance%',
    '%Action Required: Deel Outstanding Invoices%',
    '%Supporting documentation for Payout request%',
    '%Invoice Follow Ups%',
    '%Your Proof of Address has been verified!%',
    '%Proof of Location Verification Needed%',
    '%Proof of Location Verification Needed (Withdrawal Method)%',
    '%Action required: Please provide an alternative POA document%',
    '%Your Deel account has been verified!%',
    '%Overdue invoices%',
    '%Further documentation necessary%',
    '%Deel - Customer Due Diligence%',
    '%UPS: Wij hebben uw vraag ontvangen!%',
    '%UPS: We Received Your Inquiry!%',
    '%On hold dlocal payment%',
    '%Manual KYC needed%',
    '%Action required:  Please provide an alternative identification document%',
    '%Action needed: Please update your identity verification document (selfie)%',
    '%Action required:  Please provide a Proof of Address document%',
    '%Action Required: Deel Outstanding Invoices%',
    '%Additional documentation required for account verification%',
    '%Additional documentation required for entity verification%',
    '%Please update your verification documents%',
    '%RFI for Transaction id%',
    '%Your Deel account has been verified!%'
    '%Payment Dispute:%'
    )
%}

with zd_tickets_field_history as (-- noqa: PRS
    select *
    from {{ ref('int_zendesk_support_deel__tickets_field_history_rf') }} -- noqa: PRS
),

tickets_base as (
    select * from {{ ref('base_zendesk_support_deel__tickets') }}
),

int_users as (
    select *
    from {{ ref('int_zendesk_support_deel__users') }}
),

mapped_tagged_events as (
    select *
    from {{ ref('base_int_zendesk_support_deel__tags_events') }}
),

satisfaction_ratings_base as (
    select *
    from {{ ref('int_zendesk_support_deel__satisfaction_rating') }}
),

tickets_field_history_aggregated as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_field_history_aggregated') }}
),

int_aisat_scores as (
    select *
    from {{ ref('int_aisat_scores') }}
),

int_root_causes as (
    select *
    from {{ ref('int_root_causes') }}
),

{#ai_zendesk_ticket_summary as (
    select
        ticket_id,
        issue_summary,
        issue_itemised
    from {{ ref('stg_data_science_deel__zendesk_ticket_summary') }}
),#}

zendesk_ticket_comments as (
    select *
    from {{ ref('int_zendesk_support_deel__ticket_comments_aggregated') }}
),

satisfaction_ratings as (
    select
        csat.*,
        max_by(field_history.field_value_raw, field_history.field_updated_at) as csat_group_id,
        max_by(field_history.field_value, field_history.field_updated_at) as csat_group_name,
        max_by(field_history.assigned_group_category, field_history.field_updated_at) as csat_group_category
    from satisfaction_ratings_base as csat
        left join zd_tickets_field_history as field_history
            on
                csat.ticket_id = field_history.ticket_id
                and csat.csat_inserted_at >= field_history.field_updated_at
    where field_history.field_name = 'group_id'
    group by all
),

admin_tags as ( --CTE to get organizations tags in Admin
    select
        cast(organization_id as varchar) as organization_id,
        boolor_agg(tag_id in ({{ paygroup_tag_ids() }})) as is_org_tagged_paygroup_in_admin,
        max(iff(tag_id = '512', true, false)) as is_org_tagged_ab_test_control_group_in_admin,
        max(iff(tag_id = '513', true, false)) as is_org_tagged_ab_test_experimental_group_in_admin,
        max(iff(tag_id = '512', tag_assigned_at, null)) as org_tagged_ab_test_control_group_in_admin_at,
        max(iff(tag_id = '513', tag_assigned_at, null)) as org_tagged_ab_test_experimental_group_in_admin_at
    from {{ ref('product_admin_tags') }}
    group by organization_id
),

int_contracts as (
    select
        contract_id,
        contract_oid,
        worker_email
    from {{ ref('int_contracts') }}
    group by all
),

payroll_communication_center as ( --CTE to add datapoints coming from  PCC
    select
        zendesk_ticket_id,
        legal_entity_id,
        affected_employee_contract_id,
        payroll_event_id
    from {{ ref('stg_deel_public__payroll_support_requests') }}
    group by all
),

payroll_affected_employee as (--CTE to get employee affected from ticket messages
    select
        tb.ticket_id,
        ic.worker_email as payroll_affected_employee_email
    from
        tickets_base as tb
        left join int_contracts as ic
            on tb.payroll_affected_employee_contract_oid = ic.contract_oid
    group by all
),

final as (
    select
        t.ticket_id,
        t.is_allow_channelback,
        t.assignee_id,
        t.brand_id,
        t.created_at,
        t.created_date_category,
        t.created_half_interval,
        t.description,
        t.due_at,
        t.external_id,
        t.forum_topic_id,
        t.group_id,
        t.has_incidents,
        t.is_public,
        t.updated_at,
        t.organization_id,
        t.priority,
        t.problem_id,
        t.recipient_email,
        t.requester_id,
        t.status,
        t.subject,
        t.submitter_id,
        t.sunshine_user_id,
        t.sunshine_conversation_id,
        t.ex_escalated_ticket_id,
        t.escalated_from_ticket_id,
        t.follow_up_from_ticket_id,
        t.transferred_from_ticket_id,
        t.fin_crime_escalated_ticket_id,
        t.payroll_escalated_ticket_id,
        t.legal_escalated_ticket_id,
        t.mobility_escalated_ticket_id,
        t.global_payroll_escalated_ticket_id,
        t.escalated_side_ticket_id,
        t.escalator_user_id,
        tg.is_tagged_escalation_declined_user_id as escalation_declined_user_id,
        t.side_ticket_id,
        coalesce(t.deel_ai_conversation_id, try_cast(tg.tagged_deel_conversation_id as integer)) as deel_ai_conversation_id,
        t.zowie_conversation_id,
        field_history.feedback_agent_id,
        field_history.agent_assigned_atm_incident_raised_user_id,
        t.ticket_form_id,
        csat.csat_group_id,
        iff(
            t.transferred_from_ticket_id is not null or t.follow_up_from_ticket_id is not null,
            null,
            t.escalated_from_ticket_id
        ) as escalated_from_ticket_id_cleaned,
        t.follow_up_from_ticket_id as follow_up_from_ticket_id_cleaned,
        iff(t.follow_up_from_ticket_id is not null, null, t.transferred_from_ticket_id) as transferred_from_ticket_id_cleaned,

        t.type,
        t.url,
        case
            when t.via_channel in ('native_messaging', 'sunshine_conversations_api', 'chat') then 'native_messaging'
            when t.via_channel in ('api', 'web') and tg.is_tagged_escalated_to_phone_support = 1 then 'voice'

            -- Email categories breakdown
            when
                t.via_channel in ('email', 'api', 'web', 'system') and tg.is_tagged_escalated_to_phone_support is null
                and t.all_tags_aggregated ilike '%formcrafts_support_form%' then 'external_form_email'

            when
                t.via_channel in ('email', 'api', 'web', 'system') and tg.is_tagged_escalated_to_phone_support is null
                and t.all_tags_aggregated ilike '%internal_form%' then 'internal_support_form_email'

            when
                t.via_channel in ('email', 'api', 'web', 'system') and tg.is_tagged_escalated_to_phone_support is null
                and requester.email ilike '%@deel.com%'
                and requester.agent_department = 'COGS - Customer Success' then 'csm_forwarded_to_client_support_email'

            when
                t.via_channel in ('email', 'api', 'web', 'system') and tg.is_tagged_escalated_to_phone_support is null
                and t.all_tags_aggregated ilike '%zowie_email_flow%'
                and t.all_tags_aggregated not ilike '%inhouse_email_flow%'
                then 'zowie_chatbot_email'

            when
                t.via_channel in ('email', 'api', 'web', 'system') and tg.is_tagged_escalated_to_phone_support is null
                and t.all_tags_aggregated ilike '%inhouse_email_flow%' then 'deel_ai_email'

            when
                t.via_channel in ('email', 'api', 'web', 'system') and tg.is_tagged_escalated_to_phone_support is null
                and t.all_tags_aggregated ilike '%in-app-message%' then 'gp_comms_center_email'

            when
                t.via_channel in ('email', 'api', 'web', 'system') and tg.is_tagged_escalated_to_phone_support is null
                and t.all_tags_aggregated ilike '%email_ticket%'
                and t.all_tags_aggregated not ilike '%formcrafts_support_form%'
                and t.all_tags_aggregated not ilike '%internal_form%'
                and t.all_tags_aggregated not ilike '%zowie_email_flow%'
                and t.all_tags_aggregated not ilike '%in-app-message%'
                and (requester.email not ilike '%@deel.com%' or requester.agent_department != 'COGS - Customer Success')
                then 'direct_email'
            else t.via_channel
        end as via_channel_updated,

        case
            when via_channel_updated in ('native_messaging', 'sunshine_conversations_api', 'chat') then 'native_messaging'
            when via_channel_updated ilike '%_email' then 'email'
            when via_channel_updated in ('instagram_dm', 'sunshine_conversations_facebook_messenger', 'sunshine_conversations_twitter_dm', 'whatsapp')
                then 'social_media'
            when via_channel_updated = 'voice' then 'voice'
            when via_channel_updated in ('sms', 'mobile') then 'mobile'
            when via_channel_updated in ('side_conversation', 'sample_ticket') then 'internal'
            else t.via_channel_category
        end as via_channel_category,
        t.via_source_from_id,
        t.via_source_from_title,
        t.relationship_to_source,
        --t.custom_root_cause_support,
        t.user_role_in_admin,
        t.issue_type,
        t.entry_point,
        t.requester_country,
        requester.role as requester_role,
        coalesce(t.employee_country, t.employee_country_enterprise) as employee_country,
        t.support_internal_help_request_type,
        t.opening_team_identity,
        t.what_is_your_request_or_inquiry_related_to,
        t.what_is_the_target_pod,
        t.why_did_the_user_reach_out,

        -- CSAT details
        coalesce(csat.csat_source, 'Zendesk') as csat_source,
        csat.csat_agent_email,
        coalesce(csat.csat_group_category, field_history.csat_group_assigned_category) as csat_group_category,
        coalesce(csat.csat_owner_agent_id, field_history.csat_owner_agent_id::string, t.csat_owner_agent_id::string) as csat_owner_agent_id,
        t.csat_owner_agent_name,
        coalesce(csat.csat_reason, field_history.csat_reason, t.csat_reason) as csat_reason,
        t.agent_resolution,
        coalesce(csat.csat_other_feedback, t.other_feedback) as other_feedback,
        coalesce(csat.csat_followup_answer, field_history.csat_agent_csat_followup, t.agent_csat_followup) as agent_csat_followup,
        coalesce(csat.csat_score, field_history.csat_score, t.agent_csat_score) as agent_csat_score,
        iff(
            coalesce(csat.csat_score, field_history.csat_score, t.agent_csat_score) is not null,
            true, false
        ) as has_csat_score,
        t.csat_answer1,
        t.csat_answer2,
        t.csat_additional_feedback,
        csat.channel as csat_channel,
        csat.enduser_profile_type as csat_enduser_type,
        iff(
            has_csat_score = true,
            coalesce(csat.csat_inserted_at, field_history.csat_created_at, field_history.solved_at),
            null
        ) as csat_inserted_at,
        field_history.is_negative_csat,
        csat.csat_group_name,

        -- AISAT details
        aisat.zd_final_sat_score as agent_aisat_score,
        aisat.zd_aisat_created_at as agent_aisat_created_at,
        aisat.ai_final_sat_score as ai_aisat_score,
        aisat.ai_aisat_created_at,
        aisat.total_final_aisat_score,
        aisat.ticket_aisat_count,

        -- Root Cause details
        -- Zendesk RC - Original field
        rootcause.zd_rc_0,
        rootcause.zd_rc_0_domain,
        rootcause.zd_rc_0_product_team,
        rootcause.zd_rc_0_business_unit,
        rootcause.zd_rc_0_primary_product_code,
        rootcause.zd_rc_0_product_vertical,
        -- Zendesk RC - New App Selector
        rootcause.zd_rc_from_new_app_0,
        rootcause.zd_rc_from_new_app_0_domain,
        rootcause.zd_rc_from_new_app_0_product_team,
        rootcause.zd_rc_from_new_app_0_product_vertical,
        -- Zendesk RC - DS Assigned RC (3)
        rootcause.ds_zd_rc_3,
        rootcause.ds_zd_rc_3_domain,
        rootcause.ds_zd_rc_3_product_team,
        rootcause.ds_zd_rc_3_product_vertical,
        -- Zendesk RC - DS Summary (1)
        rootcause.ds_zd_rc_summary_1,
        rootcause.ds_zd_rc_itemised_1,
        -- Zendesk RC - DS Contextual (2)
        rootcause.ds_zd_rc_contextual_category_2,
        rootcause.ds_zd_rc_contextual_subcategory_2,
        rootcause.ds_zd_rc_contextual_summary_2,
        rootcause.ds_zd_rc_contextual_top_issues_2,
        -- Zendesk App -Embedded AI in ZD UI
        t.zd_app_ai_sentiment,
        t.zd_app_ai_sentiment_reasoning,
        t.zd_app_ai_sentiment_comment_count,
        t.zd_app_ai_summary,
        t.zd_app_ai_urgency_check,
        t.zd_app_ai_urgency_comment_posted,
        t.zd_app_ai_urgency_detector_flow,

        --Others
        t.internal_help_reason,
        t.why_sla_missed,
        t.how_easy_difficult_was_this_to_handle,
        t.agent_feedback,
        t.timezone,
        t.was_manager_involved,
        t.what_is_the_issue_about_techops,
        t.explain_the_core_issue_reported_techops,
        t.od_article_efficiency,
        t.is_there_a_relevant_open_deel_article,
        t.is_the_relevant_information_available_in_open_deel,
        t.would_you_suggest_adding_it_in_open_deel,
        t.link_to_open_deel_article_used,
        t.was_screen_sharing_used,
        t.destination_country,
        t.incident_type,
        t.has_manager_reviewed,
        t.is_this_a_long_process,
        t.is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment,
        t.can_be_handled_by_the_support_team,
        t.is_long_process_workbench_link_valid,
        t.is_ae_leading_the_convo,
        t.reason_for_incident_and_action,
        t.incident_comment,
        t.what_action_is_required_from_payroll,
        t.choose_the_stakeholder,
        t.reason_for_fast_lane,
        t.proactive_call_rejection_reason,
        t.proactive_call_rejection_reason_other,
        t.vensure_issue_reporter_name_and_department,
        t.vensure_escalation_topic,
        t.vensure_issue_urgency,
        t.manual_long_process_category,
        t.credit_control_reason,
        t.long_process_tracker_status,
        t.long_process_workbench_tracker_value,
        t.long_process_sla_business_days,
        (split(t.long_process_sla_business_days, '_')[0] * 7 * 24) as long_process_sla_business_hours,
        t.hofy_product_area,
        t.g2n_was_the_variance_report_used,
        t.g2n_why_do_we_still_need_to_escalate,
        t.g2n_what_was_the_reason_provided,
        t.g2n_have_you_been_overpaid_or_underpaid,
        t.seconds_spent_on_last_ticket_update,
        t.total_seconds_spent_on_ticket,
        t.escalation_decline_reason,
        case -- for tickets both this field was created, we replicate the logic of the field
            when
                t.subject in ('Welcome to Deel, let''s get you signed up', 'Get started on your new role at Deel')
                and t.via_channel_raw = 'api'
                then 'outbound_ticket' -- EOR 2.0 outbound bulk emails
            when
                t.subject ilike any {{ outbound_subject_list }}
                then 'outbound_ticket' -- incorrectly categorised as raised here https://letsdeel.slack.com/archives/C08E2N8656V/p1747154366205519?thread_ts=1745313987.016739&cid=C08E2N8656V
            when
                t.all_tags_aggregated ilike any (
                    '%auto_comms_termination_client%'
                )
                and t.via_channel_raw = 'api'
                then 'outbound_ticket' -- termination outbound bulk emails
            when
                t.subject ilike any (
                    '%Your NOC document is available now%', '%Follow up: Your outstanding Deel invoices%'
                )
                and t.via_channel_raw = 'api'
                then 'outbound_ticket' -- outbound emails
            when
                coalesce(t.organization_name, '') != 'Deel'
                and submitter.role in ('agent', 'admin')
                and t.first_comment_is_public
                and t.via_channel_raw = 'web' -- webform
                and not contains(t.all_tags_aggregated, 'internal_form,')
                then 'outbound_ticket' -- outbound tickets created in UI
            else 'inbound_ticket' -- default is inbound
        end as outbound_inbound_logic,
        coalesce(
            t.outbound_inbound, -- field directly from ZD
            outbound_inbound_logic
        ) as outbound_inbound,
        t.outbound_inbound as outbound_inbound_raw, -- added for debugging
        t.via_channel_raw, -- added for debugging
        field_history.deel_advance_decision,
        field_history.poa_decision,
        field_history.eor_quote_decision,
        field_history.product_area,
        field_history.request_type,
        field_history.duration_ft_pending_fintech_support,
        field_history.duration_ft_pending_internal_escalations,
        field_history.duration_ft_pending_psp,
        t.brand_name,
        t.sf_tier,
        t.sf_team_size,
        t.zd_profile_type,
        t.admin_tag,
        t.escalation_macro_type,
        t.fintech_escalation_type,
        t.success_scale_pooled_request_type,
        t.mobility_case_link,

        substring(t.description, position('Amount: **', t.description) + 10, position('USD', t.description) + -11) as advance_amount,
        substring(t.description, position('Contract ID', t.description) + 15, 7) as quote_contract_id,
        {{ datediff_hours_excluding_weekends('t.created_at', current_timestamp()) }} as time_from_created_to_now_business_hours,
        (datediff(minute, t.created_at, current_timestamp()) / 60) as time_from_created_to_now_hours,
        nullif(field_history.falcon_reported, '') as num_days_flagged_by_falcon,

        iff(t.form_name in ('Employee Experience', 'HR Experience'), 'HR Experience', t.form_name) as form_name,
        case
            when t.form_name = 'Support Internal requests' and t.external_id is not null
                then nullif(substring(t.external_id, position('ticket:', t.external_id) + 7), '')
        end as internal_request_original_ticket_id,
        field_history.first_ever_form_name,
        t.all_tags_aggregated,

        t.is_jira_active,
        t.is_spam_root_cause,
        t.brand_is_active,
        t.brand_is_default,

        --Tickets tagging for different flows
        (
            escalated_from_ticket_id_cleaned is null
            and transferred_from_ticket_id_cleaned is null
            and follow_up_from_ticket_id_cleaned is null
        ) as is_root_ticket,
        tg.is_tagged_norah_pod as is_norah,
        tg.is_tagged_cx_escalated_to_external_teams as is_cx_escalated,
        tg.is_tagged_escalated_to__hrx as is_cx_escalated_to_ex,
        tg.is_tagged_cx_escalated_to_external_teams as is_cx_escalated_to_external_teams,
        tg.is_tagged_escalated_to__techops as is_cx_escalated_to_techops,
        tg.is_tagged_escalated_to__jira as is_cx_escalated_to_jira,
        tg.is_tagged_escalated_to__mobility as is_cx_escalated_to_mobility,
        tg.is_tagged_isaac_pod as is_isaac,
        tg.is_tagged_layla_pod as is_layla,
        tg.is_tagged_client_pod as is_client_pod,
        tg.is_tagged_core_pod as is_core_pod,
        tg.is_tagged_country_pod as is_country_pod,
        tg.is_tagged_support_ticket,
        tg.is_tagged_reviews_pod as is_reviews_pod,
        tg.is_tagged_client_churn_risk as has_tag_client_churn_risk,
        tg.is_tagged_csm_to_call_client_or_request_to_call_client as has_tag_csm_to_call_client_or_request_to_call_client,
        tg.is_tagged_upset_client as has_tag_upset_client,
        tg.is_tagged_dsat_remediation as has_tag_dsat_remediation,
        tg.is_tagged_escalated_from_support as tags_escalated_from_support,
        tg.is_tagged_deescalated_to_support as tags_deescalate_to_support,
        tg.is_tagged_no_activity_for_3_days,
        tg.is_tagged_variance_used as tags_variance_used,
        tg.is_tagged_variance_reason_unclear as tags_variance_reason_unclear,
        tg.is_tagged_customer_escalation,
        tg.is_tagged_operational_escalation,
        tg.is_tagged_fastlane_approved as is_fastlane_approved,
        tg.is_tagged_fastlane_declined as is_fastlane_declined,
        tg.is_tagged_l2_confirmed as tags_l2_confirmed,
        try_cast(tg.ticket_linked_organization_id as integer) as ticket_linked_organization_id,
        coalesce(requester.profile_organization_id::string, ticket_linked_organization_id::string) as deel_organization_id,
        tg.is_tagged_escalated_to_phone_support as tags_escalated_to_phone_support,
        tg.ih_reason_coaching_opportunity,
        tg.ih_reason_enablement_opportunity,
        tg.incorrect_level_raise_reason,
        tg.is_tagged_cx_dsat_followup_created,
        tg.is_tagged_phone_support_dsat_ticket,
        tg.is_tagged_dsat,
        tg.is_tagged_inhouse_support_chat as tags_inhouse_support_chat,
        tg.is_tagged_copilot_loaded as tags_is_tagged_copilot_loaded,
        tg.is_tagged_copilot_suggestion_inserted as tags_copilot_suggestion_inserted,
        tg.is_tagged_hrx_support_separate_customer_escalation as is_deescalated_to_cx_by_hrx,
        tg.is_tagged_escalation_declined as is_declined_escalation_ticket,

        {{ dbt_greatest(['tg.is_tagged_norah_pod_max_at', 'tg.is_tagged_client_pod_max_at', 'tg.is_tagged_country_pod_max_at',
                        'tg.is_tagged_core_pod_max_at', 'tg.is_tagged_reviews_pod_max_at']) }} as pod_max_tagged_at,--noqa
        iff(
            t.created_at <= '2024-01-15', -- check if the date is before january 15th
            case
                when is_norah = true and is_client_pod is null then 'norah'
                when is_client_pod = true then 'client'
                when is_layla = true and is_client_pod is null then 'country'
                when is_country_pod = true then 'country'
                when is_isaac = true then 'core'
                when is_core_pod = true then 'core'
                when is_reviews_pod = true then 'r&c'
                else 'core'
            end,
            case
                when is_norah = true and tg.is_tagged_norah_pod_max_at = pod_max_tagged_at then 'norah'
                when is_client_pod = true and tg.is_tagged_client_pod_max_at = pod_max_tagged_at then 'client'
                when is_country_pod = true and tg.is_tagged_country_pod_max_at = pod_max_tagged_at then 'country'
                when is_core_pod = true and tg.is_tagged_core_pod_max_at = pod_max_tagged_at then 'core'
                when is_reviews_pod = true and tg.is_tagged_reviews_pod_max_at = pod_max_tagged_at then 'r&c'
                else 'core'
            end
        ) as tagged_pod,
        iff(tg.is_tagged_auto_closed = true, true, false) as has_autoclosed_tag,
        iff(tg.is_tagged_ai_sentiment = true, true, false) as has_ai_sentiment_tag,
        iff(tg.is_tagged_negative_sentiment = true, true, false) as has_negative_sentiment_tag,
        iff(tg.is_tagged_l1_voice_email = true, true, false) as has_l1_voice_mail_tag,
        iff(tg.is_tagged_scheduled_call = true, true, false) as has_scheduled_call_tag,
        tg.is_tagged_cx_escalated_to_external_teams_max_at as max_escalated_at, --This has all Escalations Stamps
        tg.is_tagged_escalated_to__jira_min_at as jira_escalated_at,
        tg.is_tagged_cx_escalated_to_external_teams_max_at as last_handoff_at,   --- For SOP L2 only
        tg.is_tagged_l2_confirmed_min_at as tag_l2_confirmed_at,
        tg.is_tagged_deescalated_to_support_min_at as tag_l1_incorrect_level_raise_at,
        tg.is_tagged__1_zd_incident_min_at as tag_l1_incident_at,
        tg.is_tagged_escalation_declined_min_at as tag_escalation_declined_at,
        tg.is_tagged__1_zd_incident_reviewed_at_min_at as tag_l1_incident_reviewed_at,
        admin_tags.is_org_tagged_paygroup_in_admin,
        admin_tags.is_org_tagged_ab_test_control_group_in_admin,
        admin_tags.is_org_tagged_ab_test_experimental_group_in_admin,
        admin_tags.org_tagged_ab_test_control_group_in_admin_at,
        admin_tags.org_tagged_ab_test_experimental_group_in_admin_at,
        case
            when
                t.all_tags_aggregated ilike '%withdrawals__rfi%'
                or t.all_tags_aggregated ilike '%pay-out__rfis%'
                then 'RFI'
            when t.all_tags_aggregated ilike '%fincrime__transaction_monitoring%'
                then 'Transaction Monitoring'
            when
                t.all_tags_aggregated ilike '%new_kyc_request%'
                or t.all_tags_aggregated ilike '%manual_kyc%'
                then 'KYC'
            when
                t.all_tags_aggregated ilike '%fincrime__edd_1_general%'
                or t.all_tags_aggregated ilike '%fincrime__edd_2_general%'
                or t.all_tags_aggregated ilike '%fincrime__cdd_1_general%'
                or t.all_tags_aggregated ilike '%fincrime__cdd_2_general%'
                then 'EDD'
            when
                t.all_tags_aggregated ilike '%fincrime_poa%'
                or t.all_tags_aggregated ilike '%fincrime__proof_of_location%'
                or t.all_tags_aggregated ilike '%proof_of_location%'
                then 'POA'
        end as custom_fincrime_ops_case_category,


        contains(t.all_tags_aggregated, 'not_a_ticket') as is_not_a_ticket,
        coalesce(datediff('second', t.created_at, field_history.first_closed_at) < 2, false) as was_closed_in_under_1_sec,
        (t.is_spam_root_cause or was_closed_in_under_1_sec or is_not_a_ticket) as exclude_from_analytics,
        (submitter.role in ('agent', 'admin')) as is_submitted_by_deel,

        field_history.first_group_ever,
        field_history.first_group_id_ever,
        field_history.second_group_ever,
        field_history.last_group_ever,
        field_history.first_group_category_ever,
        field_history.last_group_category_ever,
        field_history.first_group_subcategory_ever,
        escalated_gp.last_group_ever as escalated_ticket_last_group_ever,
        coalesce(escalated_gp.last_group_ever, field_history.last_group_ever) as last_group_ever_incl_escalated_ticket,

        iff(tg.is_tagged_cx_escalated_to_external_teams = true, tg.is_tagged_cx_escalated_to_external_teams_min_at, null) as first_escalated_at,
        iff(tg.is_tagged_no_activity_for_3_days = true, tg.is_tagged_no_activity_for_3_days_min_at, null) as tagged_no_activity_for_3_days_at,
        field_history.top_agent_by_assigned_time_id,
        field_history.top_agent_by_open_time_id,
        field_history.first_solver_name,
        field_history.first_assigned_at,
        field_history.first_closed_at,
        iff(t.status in ('closed', 'solved'), field_history.solved_at, null) as solved_at,
        field_history.first_open_at,

        pcc.legal_entity_id,
        pcc.affected_employee_contract_id,
        pcc.payroll_event_id,
        pae.payroll_affected_employee_email,
        comments.number_of_public_comments,
        comments.number_of_agent_public_comments,
        comments.number_of_requester_public_comments,
        comments.number_of_hrx_public_comments,
        comments.number_of_internal_comments,
        comments.number_of_agent_internal_comments,
        comments.number_of_requester_internal_comments,
        comments.first_public_comment_created_at,
        comments.first_agent_public_comment_created_at,
        comments.first_requester_public_comment_created_at,
        comments.last_public_comment_created_at,
        comments.last_agent_public_comment_created_at,
        comments.last_requester_public_comment_created_at,
        comments.last_cx_public_comment_created_at,
        comments.last_hrx_public_comment_created_at,
        comments.last_payroll_public_comment_created_at,
        comments.first_comment_created_at,
        comments.first_agent_comment_created_at,
        comments.first_requester_comment_created_at,
        comments.last_comment_created_at,
        comments.last_agent_comment_created_at,
        comments.last_requester_comment_created_at,
        comments.agent_comments_list,
        comments.agent_public_comments_list,
        comments.agent_internal_comments_list,
        comments.requester_comments_list,
        comments.all_comments_list,
        comments.number_of_attachments,
        comments.number_of_agent_attachments,
        comments.number_of_requester_attachments,
        comments.first_ticket_comment,
        comments.length_first_ticket_comment,

        submitter.email as submitter_email

    from
        tickets_base as t
        left join mapped_tagged_events as tg
            on t.ticket_id = tg.ticket_id
        left join tickets_field_history_aggregated as field_history
            on t.ticket_id = field_history.ticket_id
        left join tickets_field_history_aggregated as escalated_gp
            on t.escalated_side_ticket_id = escalated_gp.ticket_id
        left join admin_tags as admin_tags
            on tg.ticket_linked_organization_id = admin_tags.organization_id
        left join satisfaction_ratings as csat
            on t.ticket_id = csat.ticket_id
        left join int_users as submitter
            on t.submitter_id = submitter.user_id
        left join int_users as requester
            on t.requester_id = requester.user_id
        left join int_aisat_scores as aisat
            on t.ticket_id = aisat.ticket_id
        left join int_root_causes as rootcause
            on t.ticket_id = rootcause.ticket_id
        --left join ai_zendesk_ticket_summary as ai_summary
        --    on t.ticket_id = ai_summary.ticket_id
        left join payroll_communication_center as pcc
            on t.ticket_id = pcc.zendesk_ticket_id
        left join payroll_affected_employee as pae
            on t.ticket_id = pae.ticket_id
        left join zendesk_ticket_comments as comments
            on t.ticket_id = comments.ticket_id
)

select
    * exclude via_channel_updated,
    via_channel_updated as via_channel
from final

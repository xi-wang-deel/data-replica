-- int_zendesk_support_deel__tickets

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

with zd_tickets_field_history as (-- noqa: PRS
    select *
    from {{ ref('int_zendesk_support_deel__tickets_field_history_rf') }} -- noqa: PRS
),

tickets_base as (
    select * from {{ ref('base_zendesk_support_deel__tickets') }}
),

mapped_tagged_events as (
    select *
    from {{ ref('base_int_zendesk_support_deel__tags_events') }}
),

satisfaction_ratings_base as (
    select *
    from {{ ref('int_zendesk_support_deel__satisfaction_rating') }}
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

group_positions as (
    select
        ticket_id,
        max(iff(field_sequence_order_asc = 1, field_value, null)) as first_group_ever,
        max(iff(field_sequence_order_asc = 1, field_value_raw, null)) as first_group_id_ever,
        max(iff(field_sequence_order_asc = 2, field_value, null)) as second_group_ever,
        max(iff(field_sequence_order_desc = 1, field_value, null)) as last_group_ever_base,
        case
            when last_group_ever_base like '%CSM%' then 'CSM'
            when last_group_ever_base like '%L2%' then 'L2 Support'
            else last_group_ever_base
        end as last_group_ever,
        max(iff(field_sequence_order_desc = 1, assigned_group_category, null)) as last_group_category_ever,
        max(iff(field_sequence_order_asc = 1, assigned_group_category, null)) as first_group_category_ever
    from
        zd_tickets_field_history
    where field_name = 'group_id'
    group by 1
),

ticket_first_features as ( -- TODO: combine this with CTE below or create int model
/*
    This CTE takes the first value of various features for each ticket from the tickets field history.
    */
    select
        ticket_id,
        max(iff(field_name_raw = '15434374746641', field_value, null)) as hrx_form_sla_breached_explain_what_happened,
        max(iff(field_name_raw = '15238652109841', field_value, null)) as hrx_form_why_was_sla_breached,

        max(iff(field_name_raw = 'ticket_form_id', field_value, null)) as first_ever_form_name
    from
        zd_tickets_field_history
    where
        field_name_raw in ('15434374746641', '15238652109841', 'ticket_form_id')
        and field_sequence_order_asc = 1
    --         and field_value_raw is not null
    group by 1
),

first_ever_solver as (
    select
        ticket_id,
        updated_by_user_name as first_solver_name
    from zd_tickets_field_history
    where field_value_raw = 'solved'
    qualify row_number() over (partition by ticket_id order by field_updated_at asc) = 1
),

count_l2_escalated_tickets as (
    select
        ticket_id,
        count(*) as times_l2_escalated
    from zd_tickets_field_history
    where
        field_name in ('Payroll Escalated ticket', 'Ex escalated ticket')
        and field_value_raw != ''
    group by 1
    having times_l2_escalated > 0
),

ticket_features_still_active as (
    select
        ticket_id,
        max(iff(field_name = '1900004961013', field_value_raw, null)) as deel_advance_decision,
        max(iff(field_name = '1900004963053', field_value_raw, null)) as poa_decision,
        max(iff(field_name = 'EOR Quotes - Root Cause', field_value_raw, null)) as eor_quote_decision, -- is a custom_field, already joined in field_history
        max(iff(field_name = 'Product Area', field_value_raw, null)) as product_area,
        max(iff(field_name = 'What is your request or inquiry related to?', field_value_raw, null)) as request_type,
        max(iff(field_name = 'How easy/difficult was this to handle?', user_id, null)) as agent_filling_difficulty_user_id,
        max(iff(field_name = 'Agent Feedback', user_id, null)) as agent_filling_feedback_user_id,

        max(iff(
            field_name in (
                'Is there a relevant OpenDeel article?',
                'Is the relevant information available in Open Deel?',
                'Would you suggest adding it in Open Deel?'
            ),
            user_id, null
        )) as agent_filling_if_article_user_id,
        max(iff(field_name = 'Link to OpenDeel article used', user_id, null)) as agent_filling_article_link_user_id,
        max(iff(field_name = 'Was screen sharing used?', user_id, null)) as agent_filling_screensharing_user_id,
        max(iff(field_name = 'Incident Type', assigned_user_id, null)) as agent_assigned_atm_incident_raised_user_id,
        max(iff(field_name = 'Falcon reported', field_value_raw, null)) as falcon_reported,
        max(iff(field_name = 'Agent CSAT Score', assigned_group_category, null)) as csat_group_assigned_category,
        max(iff(field_name = 'Agent CSAT Score', assigned_user_id, null)) as csat_owner_agent_id,
        max(iff(field_name = 'Agent CSAT Score', field_updated_at, null)) as csat_created_at,
        max(iff(field_name = 'Agent CSAT Score', field_value, null)) as csat_score,
        max(iff(field_name = 'Agent CSAT Followup', field_value_raw, null)) as csat_agent_csat_followup,
        max(iff(field_name = 'CSAT Issue Type', field_value, null)) as csat_reason,
        max(iff(field_name = 'Negative CSAT', field_value, null)) as is_negative_csat
    from
        zd_tickets_field_history
    where
        field_name in (
            -- below field names relate to Deel Decision on Root cause
            '1900004961013',
            '1900004963053',
            'EOR Quotes - Root Cause',
            'Product Area',
            'What is your request or inquiry related to?',
            -- below field names relate to "Agent feedback fields"
            'How easy/difficult was this to handle?',
            'Agent Feedback',
            'Is there a relevant OpenDeel article?',
            'Link to OpenDeel article used',
            'Was screen sharing used?',
            'Incident Type',
            'Falcon reported',
            -- below field names relate to Agent CSATs
            'Agent CSAT Score',
            'Agent CSAT Followup',
            'CSAT Issue Type',
            'Negative CSAT'
        )
        and field_value_raw != ''
        and is_update_active = true
    group by 1
),

first_solved_after_escalated_to_l2_support as (
    select
        tg.ticket_id,
        tg.is_tagged__escalated_to_l2_support_min_at,
        min(case when tfh.field_updated_at >= tg.is_tagged__escalated_to_l2_support_min_at then tfh.field_updated_at end)
            as first_solved_after_escalated_to_l2_support_at

    from mapped_tagged_events as tg
        left join zd_tickets_field_history as tfh
            on tg.ticket_id = tfh.ticket_id
    where
        tg.is_tagged__escalated_to_l2_support_min_at is not null
        and tfh.field_name = 'status' and tfh.field_value_raw = 'solved'
    group by 1, 2
),

first_escalated_assignee as ( --CTE to retrieve the assignee name and ID at the time of the first escalation
    select
        escalation.ticket_id,
        escalation.is_tagged_cx_escalated_to_external_teams_min_at,
        escalation_assignee.field_value_raw::string as first_escalation_assignee_id,
        escalation_assignee.field_value as first_escalation_assignee_name
    from
        mapped_tagged_events as escalation

        left join zd_tickets_field_history as escalation_assignee
            on
                escalation.ticket_id = escalation_assignee.ticket_id
                and escalation.is_tagged_cx_escalated_to_external_teams_min_at >= escalation_assignee.field_updated_at
    where
        escalation_assignee.field_name = 'assignee_id'
        and escalation.is_tagged_cx_escalated_to_external_teams = true
    -- qualify clause to get the latest assignee just before the ticket was escalated
    -- without this clause, we'd have multiple rows where the assignee changes before escalation
    qualify
        row_number() over (partition by escalation.ticket_id order by escalation_assignee.field_updated_at desc) = 1
),

first_tagged_no_activity as ( --CTE to retrieve the assignee name and ID at the time of the first no_activity tag
    select
        no_activity.ticket_id,
        no_activity.is_tagged_no_activity_for_3_days_min_at,
        no_activity_assignee.field_value_raw::string as no_activity_for_3_days_assignee_id,
        no_activity_assignee.field_value as no_activity_for_3_days_assignee_name
    from
        mapped_tagged_events as no_activity

        left join zd_tickets_field_history as no_activity_assignee
            on
                no_activity.ticket_id = no_activity_assignee.ticket_id
                and no_activity.is_tagged_no_activity_for_3_days_min_at >= no_activity_assignee.field_updated_at
    where
        no_activity_assignee.field_name = 'assignee_id'
        and no_activity.is_tagged_no_activity_for_3_days = true
    -- qualify clause to get the latest assignee just before the ticket was escalated
    -- without this clause, we'd have multiple rows where the assignee changes before escalation
    qualify
        row_number() over (partition by no_activity.ticket_id order by no_activity_assignee.field_updated_at desc) = 1
),

first_proactive_call_assignee as ( --CTE to retrieve the assignee name and ID at the time of the first proactive call incident
    select
        proactive_call.ticket_id,
        proactive_call.is_tagged_proactive_call_incident_min_at,
        call_assignee.field_value_raw::string as first_proactive_call_assignee_id,
        call_assignee.field_value as first_proactive_call_assignee_name
    from
        mapped_tagged_events as proactive_call

        left join zd_tickets_field_history as call_assignee
            on
                proactive_call.ticket_id = call_assignee.ticket_id
                and proactive_call.is_tagged_proactive_call_incident_min_at >= call_assignee.field_updated_at
    where
        call_assignee.field_name = 'assignee_id'
        and proactive_call.is_tagged_proactive_call_incident = true
    -- qualify clause to get the latest assignee just before the tag for proactive call was added
    -- without this clause, we'd have multiple rows where the assignee changes before this point
    qualify
        row_number() over (partition by proactive_call.ticket_id order by call_assignee.field_updated_at desc) = 1
),

paygroup_admin_tags as ( --CTE to get organizations tagged as paygroup in Admin
    select cast(organization_id as varchar) as organization_id
    from {{ ref('product_admin_tags') }}
    where
        tag_name in ('paygroup', 'pay group customer')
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
        t.deel_ai_conversation_id,
        t.zowie_conversation_id,
        coalesce(
            active_features.agent_filling_difficulty_user_id,
            active_features.agent_filling_feedback_user_id,
            active_features.agent_filling_if_article_user_id,
            active_features.agent_filling_article_link_user_id,
            active_features.agent_filling_screensharing_user_id
        ) as feedback_agent_id,
        active_features.agent_assigned_atm_incident_raised_user_id,
        t.ticket_form_id,
        escalated_assignee.first_escalation_assignee_id,
        no_activity_assignee.no_activity_for_3_days_assignee_id,
        call_assignee.first_proactive_call_assignee_id,
        csat.csat_group_id,

        t.type,
        t.url,
        case
            when t.via_channel in ('native_messaging', 'sunshine_conversations_api', 'chat') then 'native_messaging'
            when t.via_channel in ('email', 'api', 'web', 'system') and tg.is_tagged_escalated_to_phone_support is null then 'email'
            when t.via_channel in ('api', 'web') and tg.is_tagged_escalated_to_phone_support = 1 then 'voice'
            else t.via_channel
        end as via_channel,
        case
            when via_channel in ('native_messaging', 'sunshine_conversations_api', 'chat') then 'native_messaging'
            when via_channel in ('email', 'api', 'web', 'system') then 'email'
            when
                via_channel in ('instagram_dm', 'sunshine_conversations_facebook_messenger', 'sunshine_conversations_twitter_dm', 'whatsapp')
                then 'social_media'
            when via_channel = 'voice' then 'voice'
            when via_channel in ('sms', 'mobile') then 'mobile'
            when via_channel in ('side_conversation', 'sample_ticket') then 'internal'
            else t.via_channel_category
        end as via_channel_category,
        t.via_source_from_id,
        t.via_source_from_title,
        t.relationship_to_source,
        t.root_cause_employee_experience,
        t.custom_root_cause_support,
        t.user_role_in_admin,
        t.issue_type,
        t.manual_kyc_root_cause,
        t.requester_country,
        t.new_kyc_request_root_cause,
        coalesce(t.employee_country, t.employee_country_enterprise) as employee_country,
        t.support_internal_help_request_type,
        t.opening_team_identity,
        t.what_is_your_request_or_inquiry_related_to,
        t.what_is_the_target_pod,
        t.why_did_the_user_reach_out,

        -- CSAT details
        coalesce(csat.csat_source, 'Zendesk') as csat_source,
        csat.csat_agent_email,
        coalesce(csat.csat_group_category, active_features.csat_group_assigned_category) as csat_group_category,
        coalesce(csat.csat_owner_agent_id, active_features.csat_owner_agent_id::string, t.csat_owner_agent_id::string) as csat_owner_agent_id,
        t.csat_owner_agent_name,
        coalesce(csat.csat_reason, active_features.csat_reason, t.csat_reason) as csat_reason,
        t.agent_resolution,
        coalesce(csat.csat_other_feedback, t.other_feedback) as other_feedback,
        coalesce(csat.csat_followup_answer, active_features.csat_agent_csat_followup, t.agent_csat_followup) as agent_csat_followup,
        coalesce(csat.csat_score, active_features.csat_score, t.agent_csat_score) as agent_csat_score,
        iff(
            coalesce(csat.csat_score, active_features.csat_score, t.agent_csat_score) is not null,
            true, false
        ) as has_csat_score,
        t.csat_answer1,
        t.csat_answer2,
        t.csat_additional_feedback,
        csat.channel as csat_channel,
        csat.enduser_profile_type as csat_enduser_type,
        iff(
            has_csat_score = true,
            coalesce(csat.csat_inserted_at, active_features.csat_created_at, t.created_at),
            null
        ) as csat_inserted_at,
        active_features.is_negative_csat,
        csat.csat_group_name,

        -- Custom fields
        t.custom_domain, --will update name later
        t.custom_product_team, --will update name later
        t.business_unit, -- used for core modeling
        t.primary_product_code, -- used for core modeling
        t.core_ops_program,
        t.internal_help_reason,
        t.why_sla_missed,
        t.how_easy_difficult_was_this_to_handle,
        t.agent_feedback,
        t.timezone,
        t.was_manager_involved,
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
        t.reason_for_incident_and_action,
        t.incident_comment,
        t.what_action_is_required_from_payroll,
        t.choose_the_stakeholder,
        t.ai_sentiment,
        t.ai_sentiment_reasoning,
        t.reason_for_fast_lane,
        t.proactive_call_rejection_reason,
        t.proactive_call_rejection_reason_other,
        t.ai_sentiment_comment_count,
        t.ai_summary,
        t.vensure_issue_reporter_name_and_department,
        t.vensure_escalation_topic,
        t.vensure_issue_urgency,
        t.manual_long_process_category,
        t.credit_control_reason,
        t.long_process_tracker_status,
        t.long_process_workbench_tracker_value,
        t.hofy_product_area,
        t.g2n_was_the_variance_report_used,
        t.g2n_why_do_we_still_need_to_escalate,
        t.g2n_what_was_the_reason_provided,
        t.g2n_have_you_been_overpaid_or_underpaid,
        t.seconds_spent_on_last_ticket_update,
        t.total_seconds_spent_on_ticket,
        call_assignee.first_proactive_call_assignee_name,
        t.escalation_decline_reason,

        active_features.deel_advance_decision,
        active_features.poa_decision,
        active_features.eor_quote_decision,
        active_features.product_area,
        active_features.request_type,
        t.brand_name,
        t.sf_tier,
        t.sf_team_size,
        t.zd_profile_type,
        t.admin_tag,

        substring(t.description, position('Amount: **', t.description) + 10, position('USD', t.description) + -11) as advance_amount,
        substring(t.description, position('Contract ID', t.description) + 15, 7) as quote_contract_id,
        {{ datediff_hours_excluding_weekends('t.created_at', current_timestamp()) }} as time_from_created_to_now_business_hours,
        (datediff(minute, t.created_at, current_timestamp()) / 60) as time_from_created_to_now_hours,
        l2_count.times_l2_escalated,
        nullif(active_features.falcon_reported, '') as num_days_flagged_by_falcon,

        iff(t.form_name in ('Employee Experience', 'HR Experience'), 'HR Experience', t.form_name) as form_name,
        case
            when t.form_name = 'Support Internal requests' and t.external_id is not null
                then nullif(substring(t.external_id, position('ticket:', t.external_id) + 7), '')
        end as internal_request_original_ticket_id,
        first_features.first_ever_form_name,
        t.all_tags_aggregated,

        t.is_jira_active,
        t.brand_is_active,
        t.brand_is_default,
        --Tickets tagging for different flows
        tg.is_tagged_norah_pod as is_norah,
        tg.is_tagged_norah_spam as is_norah_spam,
        tg.is_tagged_csm_email as is_csm_email,
        tg.is_tagged_halp as is_slack_norah,
        tg.is_tagged_cx_escalated_to_external_teams as is_cx_escalated,
        tg.is_tagged_escalated_to__fincrime as is_cx_escalated_to_fincrime,
        tg.is_tagged_escalated_to__fintech as is_cx_escalated_to_fintech,
        tg.is_tagged_escalated_to__hrx as is_cx_escalated_to_ex,
        tg.is_tagged_cx_escalated_to_external_teams as is_cx_escalated_to_external_teams,
        tg.is_tagged_escalated_to__sales as is_cx_escalated_to_sales,
        tg.is_tagged_escalated_to__csm as is_cx_escalated_to_csm,
        tg.is_tagged_escalated_to__payroll as is_cx_escalated_to_payroll,
        tg.is_tagged_escalated_to__techops as is_cx_escalated_to_techops,
        tg.is_tagged_escalated_to__jira as is_cx_escalated_to_jira,
        tg.is_tagged_escalated_to__dlocal as is_cx_escalated_to_dlocal,
        tg.is_tagged_escalated_to__mobility as is_cx_escalated_to_mobility,
        tg.is_tagged_isaac_pod as is_isaac,
        tg.is_tagged_layla_pod as is_layla,
        tg.is_tagged_client_pod as is_client_pod,
        tg.is_tagged_core_pod as is_core_pod,
        tg.is_tagged_country_pod as is_country_pod,
        tg.is_tagged_support_ticket,
        tg.is_tagged_reviews_pod as is_reviews_pod,
        tg.is_tagged_long_hold_exit as is_long_hold_exit,
        tg.is_tagged_reopened_by_jira_update as is_reopened_by_jira_update,
        tg.is_tagged_client_churn_risk as has_tag_client_churn_risk,
        tg.is_tagged_csm_to_call_client_or_request_to_call_client as has_tag_csm_to_call_client_or_request_to_call_client,
        tg.is_tagged_upset_client as has_tag_upset_client,
        tg.is_tagged_reviews_no_response_from_user as has_tag_reviews_no_response_from_user,
        tg.is_tagged_dsat_no_involvement as has_tag_dsat_no_involvement,
        tg.is_tagged_dsat_remediation as has_tag_dsat_remediation,
        tg.is_tagged_phone_support_ticket as has_tag_phone_support_ticket,
        tg.is_escalated_to_l2_support_escalated as has_tag_country_l2_escalated,
        tg.is_escalated_to_l2_support_escalated as has_tag_l1_escalated_to_l2_support,
        tg.is_tagged_poa_verification as tag_poa,
        tg.is_tagged_deel_advance as tag_advance,
        tg.is_tagged__eor_quote_requested as tag_eor_quote,
        tg.is_tagged__eor_ammendment_requested as tag_eor_amendment,
        tg.is_eor_quote_or_ammendment as tag_eor_quote_and_amendment,
        tg.is_tagged_to_be_excluded_for_cx as tags_to_exclude_for_cx,
        tg.is_tagged_non_responsive as tags_non_responsive,
        tg.is_tagged_escalated_from_support as tags_escalated_from_support,
        tg.is_tagged_deescalated_to_support as tags_deescalate_to_support,
        tg.is_tagged_tier_1 as tags_tier_1,
        tg.is_tagged_tier_2 as tags_tier_2,
        tg.is_tagged_strategic as tags_strategic,
        tg.is_tagged_admin_vip as tags_admin_vip,
        tg.is_tagged_admin_reduced_trust as tags_admin_reduced_trust,
        tg.is_tagged_client_profile_type as tags_client_profiletype,
        tg.is_tagged_employee_profile_type as tags_employee_profiletype,
        tg.is_tagged_contractor_profile_type as tags_contractor_profiletype,
        tg.is_tagged_email_ticket,
        tg.is_tagged_no_activity_for_3_days,
        tg.is_tagged_variance_used as tags_variance_used,
        tg.is_tagged_variance_reason_unclear as tags_variance_reason_unclear,
        tg.is_tagged_customer_escalation,
        tg.is_tagged_operational_escalation,

        case
            when
                tg.is_tagged_isaac_pod = true
                and tg.is_tagged_contractor_profile_type = true
                and (
                    tg.is_tagged_tier_1 = true
                    or tg.is_tagged_tier_2 = true
                    or tg.is_tagged_strategic = true
                    or tg.is_tagged_admin_vip = true
                    or tg.is_tagged_admin_reduced_trust = true
                )
                then 'Payments PC1'
            when
                tg.is_tagged_layla_pod = true
                and tg.is_tagged_client_profile_type = true
                and (
                    tg.is_tagged_tier_1 = true
                    or tg.is_tagged_tier_2 = true
                    or tg.is_tagged_strategic = true
                    or tg.is_tagged_admin_vip = true
                    or tg.is_tagged_admin_reduced_trust = true
                )
                then 'People PC1'
            when
                tg.is_tagged_isaac_pod is null
                and tg.is_tagged_layla_pod is null
                and tg.is_tagged_client_profile_type = true
                and (
                    tg.is_tagged_tier_1 = true
                    or tg.is_tagged_tier_2 = true
                    or tg.is_tagged_strategic = true
                    or tg.is_tagged_admin_vip = true
                    or tg.is_tagged_admin_reduced_trust = true
                )
                then 'Platform PC1'
            when
                tg.is_tagged_isaac_pod = true
                and (tg.is_tagged_employee_profile_type = true or tg.is_tagged_contractor_profile_type = true)
                and (
                    tg.is_tagged_tier_1 = true
                    or tg.is_tagged_tier_2 = true
                    or tg.is_tagged_strategic = true
                    or tg.is_tagged_admin_vip = true
                    or tg.is_tagged_admin_reduced_trust = true
                )
                then 'Payments PC2'
            when
                tg.is_tagged_layla_pod = true
                and (tg.is_tagged_employee_profile_type = true or tg.is_tagged_contractor_profile_type = true)
                and (
                    tg.is_tagged_tier_1 = true
                    or tg.is_tagged_tier_2 = true
                    or tg.is_tagged_strategic = true
                    or tg.is_tagged_admin_vip = true
                    or tg.is_tagged_admin_reduced_trust = true
                )
                then 'People PC2'
            when
                tg.is_tagged_isaac_pod is null
                and tg.is_tagged_layla_pod is null
                and (tg.is_tagged_employee_profile_type = true or tg.is_tagged_contractor_profile_type = true)
                and (
                    tg.is_tagged_tier_1 = true
                    or tg.is_tagged_tier_2 = true
                    or tg.is_tagged_strategic = true
                    or tg.is_tagged_admin_vip = true
                    or tg.is_tagged_admin_reduced_trust = true
                )
                then 'Platform PC2'
            when
                tg.is_tagged_isaac_pod = true
                and tg.is_tagged_tier_1 is null
                and tg.is_tagged_tier_2 is null
                and tg.is_tagged_strategic is null
                and tg.is_tagged_admin_vip is null
                and tg.is_tagged_admin_reduced_trust is null
                then 'Payments PC3'
            when
                tg.is_tagged_layla_pod = true
                and tg.is_tagged_tier_1 is null
                and tg.is_tagged_tier_2 is null
                and tg.is_tagged_strategic is null
                and tg.is_tagged_admin_vip is null
                and tg.is_tagged_admin_reduced_trust is null
                then 'People PC3'
            when
                tg.is_tagged_isaac_pod is null
                and tg.is_tagged_layla_pod is null
                and tg.is_tagged_tier_1 is null
                and tg.is_tagged_tier_2 is null
                and tg.is_tagged_strategic is null
                and tg.is_tagged_admin_vip is null
                and tg.is_tagged_admin_reduced_trust is null
                then 'Platform PC3'
        end as pod_priority_case,
        tg.is_tagged_fastlane_approved as is_fastlane_approved,
        tg.is_tagged_fastlane_declined as is_fastlane_declined,
        tg.is_tagged_l2_misescalated as tags_l2_misescalated,
        tg.is_tagged_l2_confirmed as tags_l2_confirmed,
        tg.is_tagged_frt_is_breached as tags_frt_is_breached,
        try_cast(tg.ticket_linked_organization_id as integer) as ticket_linked_organization_id,
        tg.is_tagged_escalated_to_phone_support as tags_escalated_to_phone_support,
        tg.is_tagged_2fa_call_back as tags_2fa_call_back,
        tg.is_tagged_enterprise as tags_enterprise,
        tg.ih_reason_coaching_opportunity,
        tg.ih_reason_enablement_opportunity,
        tg.incorrect_level_raise_reason,
        tg.is_tagged_cx_dsat_followup_created,
        tg.is_tagged_phone_support_dsat_ticket,
        tg.is_tagged_dsat,
        tg.is_tagged_hrx_support_separate_customer_escalation as is_deescalated_to_cx_by_hrx,
        tg.is_tagged_escalation_declined as is_declined_escalation_ticket,
        tg.is_tagged_proactive_call_incident,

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
        iff(
            tg.is_tagged_escalated_to_slack_consult is null
            or tg.is_tagged_escalated_to_slack_consult is null
            or tg.is_tagged_cx_escalated_to_external_teams = true,
            false,
            true
        )
            as has_tag_l2_slack_consult,
        gp.last_group_category_ever,
        iff(tg.is_tagged_smb_pooled_scale = true, true, false) as has_smb_pooled_scale_tag,
        iff(tg.is_tagged_pooled_scale_tx_to_support = true, true, false) as has_pooled_scale_tx_to_support_tag,
        iff(tg.is_tagged_smb = true, true, false) as has_smb_tag,
        iff(tg.is_tagged_l1_voice_email = true, true, false) as has_l1_voice_mail_tag,
        iff(tg.is_tagged_scheduled_call = true, true, false) as has_scheduled_call_tag,
        iff(tg.is_cx_transfered = true, true, false) as has_cx_transfer_to_another_pod_tag,
        tg.is_tagged_cx_escalated_to_external_teams_max_at as max_escalated_at, --This has all Escalations Stamps
        tg.is_tagged_claim_ticket_min_at as claimed_at,
        tg.is_tagged_escalated_to__jira_min_at as jira_escalated_at,
        tg.is_tagged_escalated_to_slack_consult_min_at as slack_consult_escalated_at,
        tg.is_tagged__escalated_to_l2_support_min_at as tag_l1_escalated_to_l2_support_at,
        tia2.first_solved_after_escalated_to_l2_support_at,
        tg.is_tagged_cx_escalated_to_external_teams_max_at as last_handoff_at,   --- For SOP L2 only
        tg.is_tagged_escalated_to__fintech_min_at as escalated_to_fintech_at,
        tg.last_escalated_to as handoff_destination, ---dummy
        tg.is_tagged_support_handoff_breached_min_at as tag_handoff_breach_at,
        tg.is_tagged_support_internal_sla_breached_min_at as tag_internal_breach_at,
        tg.is_tagged_support_external_sla_breached_min_at as tag_external_breach_at,
        tg.is_tagged_support_extended_sla_breached_min_at as tag_extended_breach_at,
        tg.is_tagged_l2_confirmed_min_at as tag_l2_confirmed_at,
        iff(tg.is_tagged_support_handoff_breached_min_at is not null, true, false) as is_handoff_breached,
        iff(tg.is_tagged_support_internal_sla_breached_min_at is not null, true, false) as is_internally_breached,
        iff(tg.is_tagged_support_external_sla_breached_min_at is not null, true, false) as is_externally_breached,
        iff(tg.is_tagged_support_extended_sla_breached_min_at is not null, true, false) as is_extendedly_breached,
        iff(tg.is_tagged_l2_confirmed_min_at is not null, true, false) as is_l2_handoff_confirmed,
        iff(tg.is_tagged_platform_project_min_at < coalesce(tg.is_tagged_isaac_pod_min_at, tg.is_tagged_layla_pod_min_at), true, false)
            as was_first_assigned_to_platform_and_internally_escalated,
        case
            when tg.is_tagged_platform_project_min_at < tg.is_tagged_isaac_pod_min_at and tg.is_tagged_layla_pod_min_at is null then 'isaac'
            when
                tg.is_tagged_platform_project_min_at < tg.is_tagged_isaac_pod_min_at and tg.is_tagged_isaac_pod_min_at > tg.is_tagged_layla_pod_min_at
                then 'isaac'
            when tg.is_tagged_platform_project_min_at < tg.is_tagged_layla_pod_min_at and tg.is_tagged_isaac_pod_min_at is null then 'layla'
            when
                tg.is_tagged_platform_project_min_at < tg.is_tagged_layla_pod_min_at and tg.is_tagged_layla_pod_min_at > tg.is_tagged_isaac_pod_min_at
                then 'layla'
        end as platform_internally_escalated_to,
        tg.is_tagged_platform_project_min_at as tag_platform_project_at,
        tg.is_tagged_dsat_no_involvement_min_at as tag_dsat_no_involvement_at,
        tg.is_tagged_dsat_remediation_min_at as tag_dsat_remediation_at,
        tg.is_tagged_deescalated_to_support_min_at as tag_l1_incorrect_level_raise_at,
        tg.is_tagged_escalated_to_phone_support_min_at as tag_escalated_to_phone_support_at,
        tg.is_tagged__1_zd_incident_min_at as tag_l1_incident_at,
        tg.is_tagged__1_zd_incident_reviewed_at_min_at as tag_l1_incident_reviewed_at,
        tg.csat_score_min_at as tag_agent_csat_at,
        tg.is_tagged_proactive_call_incident_min_at as tag_proactive_call_incident_at,
        tg.is_tagged_escalation_declined_min_at as tag_escalation_declined_at,
        iff(admin_tags.organization_id is not null, true, false) as is_paygroup_tag_in_admin,
        t.is_spam_root_cause,

        gp.first_group_ever,
        gp.first_group_id_ever,
        gp.second_group_ever,
        gp.last_group_ever,
        gp.first_group_category_ever,
        escalated_gp.last_group_ever as escalated_ticket_last_group_ever,
        coalesce(escalated_gp.last_group_ever, gp.last_group_ever) as last_group_ever_incl_escalated_ticket,
        first_features.hrx_form_sla_breached_explain_what_happened,
        first_features.hrx_form_why_was_sla_breached,

        iff(tg.is_tagged_cx_escalated_to_external_teams = true, tg.is_tagged_cx_escalated_to_external_teams_min_at, null) as first_escalated_at,
        iff(tg.is_tagged_no_activity_for_3_days = true, tg.is_tagged_no_activity_for_3_days_min_at, null) as tagged_no_activity_for_3_days_at,
        first_solver.first_solver_name


    from
        tickets_base as t
        left join mapped_tagged_events as tg
            on t.ticket_id = tg.ticket_id
        left join ticket_first_features as first_features
            on t.ticket_id = first_features.ticket_id
        left join ticket_features_still_active as active_features
            on t.ticket_id = active_features.ticket_id
        left join group_positions as gp
            on t.ticket_id = gp.ticket_id
        left join first_ever_solver as first_solver
            on t.ticket_id = first_solver.ticket_id
        left join group_positions as escalated_gp
            on t.escalated_side_ticket_id = escalated_gp.ticket_id
        left join first_solved_after_escalated_to_l2_support as tia2
            on t.ticket_id = tia2.ticket_id
        left join count_l2_escalated_tickets as l2_count
            on t.ticket_id = l2_count.ticket_id
        left join first_escalated_assignee as escalated_assignee
            on t.ticket_id = escalated_assignee.ticket_id
        left join first_tagged_no_activity as no_activity_assignee
            on t.ticket_id = no_activity_assignee.ticket_id
        left join first_proactive_call_assignee as call_assignee
            on t.ticket_id = call_assignee.ticket_id
        left join paygroup_admin_tags as admin_tags
            on tg.ticket_linked_organization_id = admin_tags.organization_id
        left join satisfaction_ratings as csat
            on t.ticket_id = csat.ticket_id
)

select *
from final

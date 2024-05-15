-- int_zendesk_support_deel__tickets.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with zd_tickets_field_history as (-- noqa: PRS
    select *
    from {{ ref('stg_zendesk_support_deel__tickets_field_history') }} -- noqa: PRS
),

zd_groups as (
    select *
    from {{ ref('stg_zendesk_support_deel__groups') }}
),

zd_users as (
    select *
    from {{ ref('stg_zendesk_support_deel__users') }}
),

all_tags_aggregated as (
    select
        tg.ticket_id,
        listagg(distinct tg.tag, ', ') within group (order by tg.tag) as all_tags_aggregated
    from
        {{ ref('stg_zendesk_support_deel__tickets_tag') }} as tg
    group by 1
),

mapped_tagged_events as (
    select
        {{ dbt_utils.star(from=ref('base__int_zendesk_support_deel__tags_events')) }}
    from
        {{ ref('base__int_zendesk_support_deel__tags_events') }}
),

first_ever_group as (
    select
        t.ticket_id,
        t.value as first_group_id,
        fg.name as first_group_ever
    from
        zd_tickets_field_history as t
        left join zd_groups as fg
            on t.value = fg.group_id
    where t.field_name = 'group_id'
    qualify row_number() over (partition by t.ticket_id order by t.updated asc) = 1
),

second_ever_group as (
    select
        t.ticket_id,
        t.value as second_group_id,
        sg.name as second_group_ever
    from
        zd_tickets_field_history as t
        left join zd_groups as sg
            on t.value = sg.group_id
    where t.field_name = 'group_id'
    qualify row_number() over (partition by t.ticket_id order by t.updated asc) = 2
),

last_ever_group as (
    select
        t.ticket_id,
        t.value as last_group_id,
        case
            when fg.name like '%CSM%' then 'CSM'
            when fg.name like '%L2%' then 'L2 Support'
            else fg.name
        end as last_group_ever,
        fg.group_category as last_group_category_ever
    from
        zd_tickets_field_history as t
        left join zd_groups as fg
            on t.value = fg.group_id
    where t.field_name = 'group_id'
    qualify row_number() over (partition by t.ticket_id order by t.updated desc) = 1
),

hrx_form_sla_breached_explain_what_happened as (
    select
        t.ticket_id,
        t.value as hrx_form_sla_breached_explain_what_happened
    from
        zd_tickets_field_history as t
    where t.field_name = '15434374746641'
    qualify row_number() over (partition by t.ticket_id order by t.updated desc) = 1
),

hrx_form_why_was_sla_breached as (
    select
        t.ticket_id,
        t.value as hrx_form_why_was_sla_breached
    from
        zd_tickets_field_history as t
    where t.field_name = '15238652109841'
    qualify row_number() over (partition by t.ticket_id order by t.updated desc) = 1
),

ticket_form as (
    select
        tf.form_id,
        case
            when tf.name in ('Employee Experience', 'HR Experience') then 'HR Experience'
            else tf.name
        end as form_name
    from {{ ref('stg_zendesk_support_deel__tickets_form_history') }} as tf
    qualify row_number() over (partition by tf.form_id order by tf.created_at asc) = 1
),

first_ever_form as (
    select
        t.ticket_id,
        t.value as first_form_id,
        tf.form_name as first_ever_form_name

    from
        zd_tickets_field_history as t
        left join ticket_form as tf
            on t.value = tf.form_id
    where t.field_name = 'ticket_form_id'
    qualify row_number() over (partition by t.ticket_id order by t.updated asc) = 1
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

first_ever_assignee as (
    select
        tfh.ticket_id,
        u.name as first_assignee_name,
        u.support_team_lead as first_assignee_support_team_lead,
        u.pod_affiliation as first_assignee_pod_affiliation,
        u.user_age as first_assignee_age,
        u.agent_cohort as first_assignee_cohort,
        u.agent_cohort_starting_flag as first_assignee_cohort_starting_flag,
        (case when tfh.field_name = 'assignee_id' then tfh.updated end) as initially_assigned
    from {{ ref('stg_zendesk_support_deel__tickets_field_history') }} as tfh
        left join {{ ref('stg_zendesk_support_deel__users') }} as u
            on u.user_id = try_cast(tfh.value as integer)
    where
        tfh.field_name = 'assignee_id'
        and tfh.value is not null
        and u.role in ('agent')
    qualify row_number() over (partition by tfh.ticket_id order by tfh.updated asc) = 1
),

first_ever_solver as (
    select
        tfh.ticket_id,
        u.name as first_solver_name
    from {{ ref('stg_zendesk_support_deel__tickets_field_history') }} as tfh
        left join {{ ref('stg_zendesk_support_deel__users') }} as u
            on tfh.user_id = u.user_id
    where tfh.field_name = 'status' and tfh.value = 'solved'
    qualify row_number() over (partition by tfh.ticket_id order by tfh.updated asc) = 1
),

first_solved_after_escalated_to_l2_support as (
    select
        tg.ticket_id,
        tg.is_tagged__escalated_to_l2_support_min_at,
        min(case when tfh.updated >= tg.is_tagged__escalated_to_l2_support_min_at then tfh.updated end)
            as first_solved_after_escalated_to_l2_support_at

    from mapped_tagged_events as tg
        left join {{ ref('stg_zendesk_support_deel__tickets_field_history') }} as tfh
            on tg.ticket_id = tfh.ticket_id
    where
        tg.is_tagged__escalated_to_l2_support_min_at is not null
        and tfh.field_name = 'status' and tfh.value = 'solved'
    group by 1, 2
)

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
    t.recipient,
    t.requester_id,
    t.status,
    t.subject,
    t.submitter_id,

    t.ticket_form_id,

    t.type,
    t.url,
    case
        when t.via_channel in ('native_messaging', 'sunshine_conversations_api', 'chat') then 'native_messaging'
        when t.via_channel in ('email', 'api', 'web', 'system') and tg.is_tagged_escalated_to_phone_support is null then 'email'
        when t.via_channel = 'api' and tg.is_tagged_escalated_to_phone_support = 1 then 'voice'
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
        else via_channel
    end as via_channel_category,
    t.via_source_from_id,
    t.via_source_from_title,
    t.via_source_rel,
    t.custom_root_cause_employee_experience_,
    t.custom_root_cause_support,
    t.custom_role,
    t.is_custom_jira_active_,
    t.custom_issue_type,
    t.custom_manual_kyc_root_cause,
    t.custom_country,
    t.custom_new_kyc_request_root_cause,
    t.custom_sunshine_user_id,
    t.custom_sunshine_conversation_id,
    coalesce(t.custom_employee_country, t.custom_employee_country_enterprise) as custom_employee_country,
    t.custom_support_internal_help_request_type,
    t.opening_team_identity,
    t.custom_what_is_your_request_or_inquiry_related_to_,
    t.what_is_the_target_pod,
    t.custom_why_did_the_user_reach_out,
    t.custom_ex_escalated_ticket,
    t.custom_ticket_escalated_from,
    t.custom_fin_crime_escalated_ticket,
    t.custom_payroll_escalated_ticket,
    t.custom_legal_escalated_ticket,
    t.custom_mobility_escalated_ticket,
    t.custom_global_payroll_escalated_ticket,
    t.escalated_side_ticket,
    t.custom_escalator_id,
    t.custom_side_ticket_id,
    t.custom_domain,
    t.custom_internal_help_reason,
    t.custom_agent_owning_csat_id,
    t.custom_agent_owning_csat,
    t.custom_csat_reason,
    t.custom_agent_resolution,
    t.custom_other_feedback,
    t.custom_agent_csat_followup,
    t.custom_agent_csat_score,
    t.csat_answer1,
    t.csat_answer2,
    t.csat_additional_feedback,
    t.core_ops_program,
    t.custom_timezone,
    t.was_manager_involved,
    t.custom_why_sla_missed,
    t.custom_how_easy_difficult_was_this_to_handle,
    t.custom_agent_feedback,
    t.custom_is_there_a_relevant_open_deel_article,
    t.custom_is_the_relevant_information_available_in_open_deel,
    t.custom_would_you_suggest_adding_it_in_open_deel,
    t.custom_link_to_open_deel_article_used,
    t.custom_was_screen_sharing_used,
    t.custom_destination_country,
    t.incident_type,
    t.has_manager_reviewed,
    t.is_this_a_long_process,
    t.is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment,
    t.reason_for_incident_and_action,
    t.incident_comment,
    t.what_action_is_required_from_payroll,
    t.choose_the_stakeholder,
    t.ai_sentiment,
    t.ai_sentiment_reasoning,
    t.ai_sentiment_comment_count,
    t.manual_long_process_category,

    substring(t.description, position('Amount: **', t.description) + 10, position('USD', t.description) + -11) as advance_amount,
    substring(t.description, position('Contract ID', t.description) + 15, 7) as quote_contract_id,
    {{ datediff_hours_excluding_weekends('t.created_at', current_timestamp()) }} as time_from_created_to_now_business_hours, -- dimension for HRX
    datediff(minute, t.created_at, current_timestamp()) / 60 as time_from_created_to_now_hours,


    ur.name as submitter_name,
    ur.role as submitter_role,
    iff(ur.role = 'agent', true, false) as is_submitter_agent,
    iff(is_submitter_agent = true, 'outbound', 'inbound') as inbound_or_outbound,
    ur.email as submitter_email,
    iff(ur.email like '%@deel.com%', 'internal', 'customer') as submitter_category,
    ur.support_team_lead as submitter_team_lead,
    ur.pod_affiliation as submitter_pod,

    ur.agent_cohort as internal_help_requester_cohort,
    ur.agent_cohort_starting_flag as internal_help_requester_cohort_starting_flag,
    iff(t.created_at > ur.agent_cohort_starting_flag, true, false) as internal_help_requester_cohort_flag,
    ur4.name as escalator_name,
    ur4.support_team_lead as escalator_team_lead,
    ur4.pod_affiliation as escalator_pod,
    ur4.user_age as escalator_age,
    ur4.agent_cohort as escalator_cohort,
    ur4.agent_cohort_starting_flag as escalator_cohort_starting_flag,
    iff(t.created_at > ur4.agent_cohort_starting_flag, true, false) as escalator_cohort_flag,

    tf.form_name,
    case
        when tf.form_name = 'Support Internal requests' and ur.role = 'agent'
            then ur.support_team_lead
    end as internal_help_requester_team_lead,
    case
        when tf.form_name = 'Support Internal requests' and ur.role = 'agent'
            then ur.pod_affiliation
    end as internal_help_requester_pod,
    case
        when tf.form_name = 'Support Internal requests' and t.external_id is not null
            then nullif(substring(t.external_id, position('ticket:', t.external_id) + 7), '')
    end as internal_request_original_ticket_id,
    fef.first_ever_form_name,

    --Tickets tagging for different flows
    tags.all_tags_aggregated,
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
    tg.long_process as long_process_category,
    tg.is_tagged_cx_dsat_followup_created,
    tg.is_tagged_phone_support_dsat_ticket,
    case
        when long_process_category = 'Credit Control Client Chasers' then 'Credit Control'
        when long_process_category = 'RFIs' then 'FinCrime Ops'
        when long_process_category = 'Mobility Sales Processes' then 'Mobility'
        when long_process_category = 'Tax Advisor Requests' then 'Sorted'
        when long_process_category = 'Outbound' then 'Outbound'
        when long_process_category = 'Partner operation with (GoGlobal,LMA, captal)' then 'Scale'
        when long_process_category = 'Terminations - Scale' then 'Scale'
        when long_process_category = 'Scale - JIRA Escalations' then 'Scale'
        when long_process_category = 'Terminations' then 'HRX'
        when long_process_category = 'Onboarding' then 'HRX'
        when long_process_category = 'On Going Visa Comms' then 'Mobility'
        when long_process_category = 'Client Reconciliations' then 'Payment Ops'
        when long_process_category = 'Document Dropoff' then 'Payroll'
        when long_process_category = 'Multi Country tickets' then 'Support L1'
        when long_process_category = 'Support Escalations' then 'Support L1'
    end as long_process_team,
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
    case
        when
            tg.is_tagged_auto_closed is null
            and inbound_or_outbound = 'inbound'
            and (t.custom_root_cause_support != 'other__random/spam__random/spam' or t.custom_root_cause_support is null)
            and leg.last_group_category_ever in ('L1 Support', 'L2 Support')
            and tg.is_tagged_cx_escalated_to_external_teams is null
            then 'L1'
        when
            tg.is_tagged_auto_closed is null
            and inbound_or_outbound = 'inbound'
            and (t.custom_root_cause_support != 'other__random/spam__random/spam' or t.custom_root_cause_support is null)
            and leg.last_group_category_ever not in ('L1 Support', 'L2 Support')
            and tg.is_tagged_escalated_from_support = true
            then 'L2'
    end as ticket_absorbed_by,
    leg.last_group_category_ever,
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

    feg.first_group_ever,
    seg.second_group_ever,
    leg.last_group_ever,
    eleg.last_group_ever as escalated_ticket_last_group_ever,
    coalesce(eleg.last_group_ever, leg.last_group_ever) as last_group_ever_incl_escalated_ticket,
    ewh.hrx_form_sla_breached_explain_what_happened,
    wwb.hrx_form_why_was_sla_breached,

    iff(tg.is_tagged_cx_escalated_to_external_teams = true, tg.is_tagged_cx_escalated_to_external_teams_min_at, null) as first_escalated_at,

    pt.zd_profile_type,
    atg.admin_tag,
    sft.sf_tier,
    sfz.sf_team_size,

    b.name as brand_name,
    b.is_active as brand_is_active,
    b.is_default as brand_is_default,

    fea.first_assignee_name,
    fea.first_assignee_support_team_lead,
    fea.first_assignee_pod_affiliation,
    fea.first_assignee_age,
    fea.first_assignee_cohort,
    fea.first_assignee_cohort_starting_flag,
    fes.first_solver_name


from
    {{ ref('stg_zendesk_support_deel__tickets') }} as t
    left join {{ ref('stg_zendesk_support_deel__brands') }} as b
        on t.brand_id = b.brand_id
    left join zd_users as ur4
        on t.custom_escalator_id = ur4.user_id
    left join zd_users as ur
        on t.submitter_id = ur.user_id
    left join zd_users as req
        on t.requester_id = req.user_id
    left join zd_profile_type as pt
        on t.ticket_id = pt.ticket_id
    left join admin_tag as atg
        on t.ticket_id = atg.ticket_id
    left join sf_tier as sft
        on t.ticket_id = sft.ticket_id
    left join sf_team_size as sfz
        on t.ticket_id = sfz.ticket_id
    left join all_tags_aggregated as tags
        on t.ticket_id = tags.ticket_id
    left join mapped_tagged_events as tg
        on t.ticket_id = tg.ticket_id
    left join ticket_form as tf
        on t.ticket_form_id = tf.form_id
    left join first_ever_group as feg
        on t.ticket_id = feg.ticket_id
    left join second_ever_group as seg
        on t.ticket_id = seg.ticket_id
    left join last_ever_group as leg
        on t.ticket_id = leg.ticket_id
    left join last_ever_group as eleg
        on t.escalated_side_ticket = eleg.ticket_id
    left join first_ever_assignee as fea
        on t.ticket_id = fea.ticket_id
    left join first_ever_solver as fes
        on t.ticket_id = fes.ticket_id
    left join hrx_form_sla_breached_explain_what_happened as ewh
        on t.ticket_id = ewh.ticket_id
    left join hrx_form_why_was_sla_breached as wwb
        on t.ticket_id = wwb.ticket_id
    left join first_ever_form as fef
        on t.ticket_id = fef.ticket_id
    left join first_solved_after_escalated_to_l2_support as tia2
        on t.ticket_id = tia2.ticket_id
where tg.is_tagged_sunshine_error is null









-- IDs


-- Strings


-- Numerics


-- Booleans


-- Dates


-- Timestamps


-- Semi-structured data

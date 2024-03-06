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

zd_tickets_tag as (
    select *
    from {{ ref('stg_zendesk_support_deel__tickets_tag') }}
),

zd_tickets_tag_history as (
    select *
    from {{ ref('stg_zendesk_support_deel__tickets_tag_history') }}
),

zd_groups as (
    select *
    from {{ ref('stg_zendesk_support_deel__groups') }}
),

zd_users as (
    select *
    from {{ ref('stg_zendesk_support_deel__users') }}
),

norah_spam_tagged_or_csm as (
    select
        tg.ticket_id,
        sum(case when tg.tag = 'norah' then 1 else 0 end) as tag_norah,
        sum(case when tg.tag = 'norahspm' then 1 else 0 end) as tag_norah_spam,
        sum(case when tg.tag = 'csm_email' then 1 else 0 end) as tag_csm_email,
        sum(case when tg.tag = 'halp' then 1 else 0 end) as tag_halp,
        sum(
            case
                when
                    tg.tag in (
                        'escalate_to_kyc',
                        'escalate_to_emp_exp',
                        'sent_to_exp',
                        'escalated_to_employee_exp',
                        'escalate_to_employee_experience_l1',
                        'escalate_to_sales',
                        'escalate_to_csm',
                        'sent_to_csm',
                        'escalated_to_payroll',
                        'escalated_to_techops',
                        'jira_escalated', 'jira_created', 'jira_solved', 'jira_assignee_updated',
                        'pop_request_dlocal',
                        'escalated_to_mobility',
                        'escalated_to_fintech',
                        'l2_slack_consult',
                        'l2_escalated_to_payroll',
                        'l2_escalated_to_mobility',
                        'l2_escalated_to_hrx'

                    ) or tg.tag like 'l1_escalated_to_%' or tg.tag like 'l2_escalated_to_%'
                    then 1
                else 0
            end
        ) as tag_cx_escalated,
        sum(case when tg.tag = 'escalate_to_kyc' then 1 else 0 end) as tag_cx_escalated_to_fincrime,
        sum(case when tg.tag = 'escalated_to_fintech' then 1 else 0 end) as tag_cx_escalated_to_fintech,
        sum(
            case
                when
                    tg.tag in (
                        'escalate_to_emp_exp',
                        'sent_to_exp',
                        'escalated_to_employee_exp',
                        'escalate_to_employee_experience_l1',
                        'l2_escalated_to_hrx'
                    ) or tg.tag like '%escalated_to_l3_hrx'
                    then 1
                else 0
            end
        ) as tag_cx_escalated_to_ex,
        sum(
            case
                when
                    (tg.tag in (
                        'escalate_to_kyc',
                        'escalate_to_emp_exp',
                        'sent_to_exp',
                        'escalated_to_employee_exp',
                        'escalate_to_employee_experience_l1',
                        'escalate_to_sales',
                        'escalate_to_csm',
                        'sent_to_csm',
                        'escalated_to_payroll',
                        'escalated_to_techops',
                        'jira_escalated', 'jira_created', 'jira_solved', 'jira_assignee_updated',
                        'pop_request_dlocal',
                        'escalated_to_mobility',
                        'escalated_to_fintech',
                        'l2_slack_consult',
                        'l2_escalated_to_payroll',
                        'l2_escalated_to_mobility',
                        'l2_escalated_to_hrx'
                    ) or tg.tag like 'l1_escalated_to_%' or tg.tag like 'l2_escalated_to_%')
                    then 1
                else 0
            end
        ) as tag_cx_escalated_to_external_teams,
        sum(case when tg.tag = 'escalate_to_sales' then 1 else 0 end) as tag_cx_escalated_to_sales,
        sum(case when tg.tag in ('escalate_to_csm', 'sent_to_csm') then 1 else 0 end) as tag_cx_escalated_to_csm,
        sum(case when tg.tag in ('escalated_to_payroll', 'l2_escalated_to_payroll') or tg.tag like '%escalated_to_l3_payroll' then 1 else 0 end)
            as tag_cx_escalated_to_payroll,
        sum(case when tg.tag = 'escalated_to_techops' then 1 else 0 end) as tag_cx_escalated_to_techops,
        sum(case when tg.tag like 'jira_%' then 1 else 0 end) as tag_cx_escalated_to_jira,
        sum(case when tg.tag = 'pop_request_dlocal' then 1 else 0 end) as tag_cx_escalated_to_dlocal,
        sum(case when tg.tag in ('escalated_to_mobility', 'l2_escalated_to_mobility') or tg.tag like '%escalated_to_l3_mobility' then 1 else 0 end)
            as tag_cx_escalated_to_mobility,
        sum(case when tg.tag = 'l2_slack_consult' then 1 else 0 end) as tag_cx_escalated_to_slack_consult,
        sum(case
            when
                tg.tag like 'l2_escalated_to%'
                then 1
            else 0
        end) as tag_l2_escalated_to,
        sum(case when tg.tag = 'assigned_to_isaac' then 1 else 0 end) as tag_isaac,
        sum(case when tg.tag = 'assigned_to_layla' then 1 else 0 end) as tag_layla,
        sum(case when tg.tag like 'client_pod_%' or tg.tag like 'client_phone_support_ticket%' then 1 else 0 end) as tag_client_pod,
        sum(case when tg.tag like 'cx_core_team%' then 1 else 0 end) as tag_core_pod,
        sum(case when tg.tag like 'cx_country_team%' then 1 else 0 end) as tag_country_pod,
        sum(case when tg.tag like 'reviews_ticket' then 1 else 0 end) as tag_reviews_pod,
        sum(case when tg.tag = 'long_hold_exit' then 1 else 0 end) as tag_long_hold_exit,
        sum(case when tg.tag = 'reopened_by_jira_update' then 1 else 0 end) as tag_reopened_by_jira_update,
        sum(case when tg.tag = 'poa_verification' then 1 else 0 end) as tag_poa,
        sum(case when tg.tag = 'deel_advance' then 1 else 0 end) as tag_advance,
        sum(case when tg.tag = 'quote_requested' then 1 else 0 end) as tag_eor_quote,
        sum(case when tg.tag = 'amendment_requested' then 1 else 0 end) as tag_eor_amendment,
        sum(case when tg.tag in ('quote_requested', 'amendment_requested') then 1 else 0 end) as tag_eor_quote_and_amendment,
        sum(case when tg.tag in ('account__log_in__2fa_reset') then 1 else 0 end) as tags_to_exclude_for_cx,
        sum(case when tg.tag in ('other__user_is_non-responsive_from_the_initial_message') then 1 else 0 end) as tags_non_responsive,
        sum(case when tg.tag in ('escalated_from_support') then 1 else 0 end) as tags_escalated_from_support,
        sum(case when tg.tag in ('deescalate_to_support', 'l1_incorrect_level_raise') then 1 else 0 end) as tags_deescalate_to_support,
        sum(case when tg.tag in ('tier_1') then 1 else 0 end) as tags_tier_1,
        sum(case when tg.tag in ('tier_2') then 1 else 0 end) as tags_tier_2,
        sum(case when tg.tag in ('strategic') then 1 else 0 end) as tags_strategic,
        sum(case when tg.tag in ('admin_vip') then 1 else 0 end) as tags_admin_vip,
        sum(case when tg.tag in ('admin_reduced_trust') then 1 else 0 end) as tags_admin_reduced_trust,
        sum(case when tg.tag in ('client_profiletype') then 1 else 0 end) as tags_client_profiletype,
        sum(case when tg.tag in ('employee_profiletype') then 1 else 0 end) as tags_employee_profiletype,
        sum(case when tg.tag in ('contractor_profiletype') then 1 else 0 end) as tags_contractor_profiletype,
        sum(case when tg.tag in ('fastlane_approved') then 1 else 0 end) as tags_fastlane_approved,
        sum(case when tg.tag in ('fastlane_declined') then 1 else 0 end) as tags_fastlane_declined,
        sum(case when tg.tag in ('l2_misescalated', 'l2_marked_incorrect_level_raise') then 1 else 0 end) as tags_l2_misescalated,
        sum(case when tg.tag in ('l2_confirmed') then 1 else 0 end) as tags_l2_confirmed,
        sum(case when tg.tag in ('client_churn_risk') then 1 else 0 end) as tags_client_churn_risk,
        sum(case when tg.tag in ('csm_to_call_client', 'request_to_call_client') then 1 else 0 end)
            as tags_csm_to_call_client_or_request_to_call_client,
        sum(case when tg.tag in ('upset_client') then 1 else 0 end) as tags_upset_client,
        sum(case when tg.tag in ('reviews_no_response_from_user') then 1 else 0 end) as tags_reviews_no_response_from_user,
        sum(case when tg.tag in ('dsat_no_involvement') then 1 else 0 end) as tags_dsat_no_involvement,
        sum(case when tg.tag in ('dsat_remediation') then 1 else 0 end) as tags_dsat_remediation,
        sum(case when tg.tag in ('phone_support_ticket') then 1 else 0 end) as tags_phone_support_ticket,
        sum(case when tg.tag like '%_l2_support' and tg.tag != 'escalated_to_l2_support' then 1 else 0 end) as tags_country_l2_escalated,
        sum(case when tg.tag like 'escalated_to_l2_support' then 1 else 0 end) as tags_l1_escalated_to_l2_support,
        sum(case when tg.tag = 'escalation_requests__unnecessary_escalation__unclear_request' then 1 else 0 end)
            as tags_coaching_escalation_unclear_request,
        sum(case when tg.tag = 'escalation_requests__unnecessary_escalation__lack_of_investigation' then 1 else 0 end)
            as tags_coaching_escalation_lack_of_investigation,
        sum(case when tg.tag = 'escalation_requests__unnecessary_escalation__information_available_-_no_escalation_needed' then 1 else 0 end)
            as tags_coaching_escalation_information_available,
        sum(case when tg.tag = 'escalation_requests__necessary_escalation__information_available_-_incorrect_l2' then 1 else 0 end)
            as tags_coaching_escalation_incorrect_l2,
        sum(case when tg.tag = 'assistance_requests__unnecessary_assistance__unclear_request' then 1 else 0 end)
            as tags_coaching_assistance_unclear_request,
        sum(case when tg.tag = 'assistance_requests__unnecessary_assistance__lack_of_investigation' then 1 else 0 end)
            as tags_coaching_assistance_lack_of_investigation,
        sum(case when tg.tag = 'assistance_requests__unnecessary_assistance__information_available' then 1 else 0 end)
            as tags_coaching_assistance_information_available,
        sum(case when tg.tag = 'escalation_requests__unnecessary_escalation__spekit_-_missing/unclear_info' then 1 else 0 end)
            as tags_enablement_escalation_spekit_missing_unclear_info,
        sum(case when tg.tag = 'escalation_requests__necessary_escalation__l2_process_not_documented' then 1 else 0 end)
            as tags_enablement_escalation_l2_process_not_documented,
        sum(case when tg.tag = 'escalation_requests__necessary_escalation__ckb_-_unclear/missing_information' then 1 else 0 end)
            as tags_enablement_escalation_ckb_missing_unclear_info,
        sum(case when tg.tag = 'assistance_requests__necessary_assistance__spekit_-_missing/unclear_info' then 1 else 0 end)
            as tags_enablement_assistance_spekit_missing_unclear_info,
        sum(case when tg.tag = 'assistance_requests__necessary_assistance__ckb_-_missing/unclear_info' then 1 else 0 end)
            as tags_enablement_assistance_cbk_missing_unclear_info,
        sum(case when tg.tag = 'assistance_requests__necessary_assistance__no_defined_process' then 1 else 0 end)
            as tags_enablement_assistance_no_defined,
        sum(case when tg.tag = 'escalation_requests__unnecessary_escalation__opendeel_-_missing/unclear_info' then 1 else 0 end)
            as tags_enablement_escalation_opendeel,
        sum(case when tg.tag = 'assistance_requests__necessary_assistance__opendeel_-_missing/unclear_info' then 1 else 0 end)
            as tags_enablement_assistance_opendeel,
        sum(case when tg.tag in ('deescalate_to_support_incorrect_country', 'l1_incorrect_level_raise_incorrect_country') then 1 else 0 end)
            as tags_incorrect_level_raise_country,
        sum(
            case when tg.tag in ('deescalate_to_support_incorrect_missing_info', 'l1_incorrect_level_raise_incorrect_missing_info') then 1 else 0 end
        ) as tags_incorrect_level_raise_missing_info,
        sum(case when tg.tag in ('deescalate_to_support_incorrect_l2', 'l1_incorrect_level_raise_incorrect_l2') then 1 else 0 end)
            as tags_incorrect_level_raise_incorrect_l2,
        sum(case when tg.tag in ('deescalate_to_support_info_available', 'l1_incorrect_level_raise_info_available') then 1 else 0 end)
            as tags_incorrect_level_raise_info_available,
        sum(case when tg.tag in ('l1_incorrect_level_raise_master_ticket') then 1 else 0 end) as tags_incorrect_level_raise_master_ticket,
        sum(case when tg.tag in ('l1_incorrect_level_raise_different_team_jira') then 1 else 0 end) as tags_incorrect_level_different_team_jira,
        sum(case when tg.tag in ('frt_is_breached', 'notify_control_1') then 1 else 0 end) as tags_frt_is_breached,
        min(iff(tg.tag like 'organization_id_%', right(tg.tag, charindex('_', reverse(tg.tag)) - 1), null)) as ticket_linked_organization_id,
        sum(case when tg.tag = 'escalated_to_phone_support' then 1 else 0 end) as tags_escalated_to_phone_support,
        sum(case when tg.tag = '2fa-call-back' then 1 else 0 end) as tags_2fa_call_back,
        sum(case when tg.tag = 'enterprise' then 1 else 0 end) as tags_enterprise,
        sum(
            case
                when
                    tg.tag in (
                        'alicia_auto_closed',
                        'ex_email_auto_closed',
                        'email_auto_closed',
                        'closed_thread_auto_closed',
                        'non-monitored_notification',
                        'gabriella_auto_closed'
                    )
                    then 1
                else 0
            end
        ) as tags_auto_closed,
        sum(case when tg.tag = 'smb_-_pooled_scale' then 1 else 0 end) as tags_smb_pooled_scale,
        sum(case when tg.tag = 'pooled_scale_tx_to_support' then 1 else 0 end) as tags_pooled_escale_tx_to_support,
        sum(case when tg.tag = 'smb' then 1 else 0 end) as tags_smb,
        sum(case when tg.tag = 'l1_voice_mail' then 1 else 0 end) as tags_l1_voice_mail,
        sum(case when tg.tag = 'scheduled_call' then 1 else 0 end) as tags_scheduled_call,
        sum(case when tg.tag like 'cx_transfer_to_%' or tg.tag like 'cx_phone_transfer_to_%' then 1 else 0 end) as tags_cx_transfer_to_another_pod,
        sum(case when tg.tag = 'sunshine_error1201' then 1 else 0 end) as tags_sunshine_error1201,
        sum(case when tg.tag = 'fintech_rfi' then 1 else 0 end) as tags_fintech_rfi,
        sum(case when tg.tag = 'tax_advice_marketplace' then 1 else 0 end) as tags_tax_advice_marketplace,
        sum(case when tg.tag = 'outbound_ticket' then 1 else 0 end) as tags_outbound_ticket,
        sum(case when tg.tag = 'auto_comms_termination_client' then 1 else 0 end) as tags_auto_comms_termination_client,
        sum(case when tg.tag = 'employee_onboarding' then 1 else 0 end) as tags_employee_onboarding,
        sum(case when tg.tag = 'eor_onboarding_2.0' then 1 else 0 end) as tags_eor_onboarding_2,
        sum(case when tg.tag = 'inbound_mobility' then 1 else 0 end) as tags_inbound_mobility,
        sum(case when tg.tag = 'outbound_mobility' then 1 else 0 end) as tags_outbound_mobility,
        sum(case when tg.tag = 'pay-in_notifications' then 1 else 0 end) as tags_pay_in_notifications,
        sum(case when tg.tag = 'pay_in_overdue_invoices' then 1 else 0 end) as tags_pay_in_overdue_invoices,
        sum(case when tg.tag = 'document_dropoff' then 1 else 0 end) as tags_document_dropoff,
        sum(case when tg.tag = 'multi_country_l1_ticket' then 1 else 0 end) as tags_multi_country_l1_ticket,
        sum(case when tg.tag = 'ai-sentiment' then 1 else 0 end) as tags_ai_sentiment,
        sum(case when tg.tag = 'negative_sentiment' then 1 else 0 end) as tags_negative_sentiment,
        sum(case when tg.tag = 'cx_open_deel_material' then 1 else 0 end) as tags_cx_open_deel_material

    from
        zd_tickets_tag as tg
    group by 1
),

all_tags_aggregated as (
    select
        tg.ticket_id,
        listagg(distinct tg.tag, ', ') within group (order by tg.tag) as all_tags_aggregated
    from
        zd_tickets_tag as tg
    group by 1
),

tags_inserted_at as (
    select
        tg.ticket_id,
        min(case when tg.tag in ('escalated_to_payroll') then tg.updated end) as tag_cx_handoff_to_payroll_at,
        min(case when tg.tag in ('escalate_to_kyc') then tg.updated end) as tag_cx_handoff_to_fincrime_at,
        min(case when tg.tag in ('escalated_to_fintech') then tg.updated end) as tag_cx_handoff_to_fintech_at,
        min(case when tg.tag in ('escalated_to_mobility') then tg.updated end) as tag_cx_handoff_to_mobility_at,
        min(case when tg.tag in ('escalate_to_emp_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1') then tg.updated end)
            as tag_cx_handoff_to_ex_at,
        min(
            case
                when
                    tg.tag in (
                        'escalate_to_emp_exp',
                        'escalated_to_employee_exp',
                        'escalate_to_employee_experience_l1',
                        'escalated_to_payroll',
                        'escalate_to_kyc',
                        'escalated_to_fintech',
                        'escalated_to_mobility'
                    )
                    then tg.updated
            end
        ) as tag_last_handoff_at,
        min(case when tg.tag in ('claim_ticket') then tg.updated end) as tag_ticket_claimed_at,
        min(case when tg.tag like ('jira_%') then tg.updated end) as tag_jira_escalated_at,
        min(case when tg.tag in ('l2_slack_consult') then tg.updated end) as tag_slack_consult_escalated_at,
        min(case when tg.tag in ('escalated_to_l2_support') then tg.updated end) as tag_l1_escalated_to_l2_support_at,
        max(
            case
                when
                    tg.tag in (
                        'escalate_to_kyc',
                        'escalate_to_emp_exp',
                        'sent_to_exp',
                        'escalated_to_employee_exp',
                        'escalate_to_employee_experience_l1',
                        'escalate_to_sales',
                        'escalate_to_csm',
                        'sent_to_csm',
                        'escalated_to_payroll',
                        'escalated_to_techops',
                        'jira_escalated', 'jira_created', 'jira_solved', 'jira_assignee_updated',
                        'pop_request_dlocal',
                        'escalated_to_mobility',
                        'escalated_to_fintech',
                        'l2_slack_consult',
                        'l2_escalated_to_payroll',
                        'l2_escalated_to_mobility',
                        'l2_escalated_to_hrx'
                    ) or tg.tag like 'l1_escalated_to_%' or tg.tag like 'l2_escalated_to_%'
                    then tg.updated
            end
        ) as max_escalated_at,
        min(case when tg.tag in ('support_handoff_breach') then tg.updated end) as tag_handoff_breach_at,
        min(case when tg.tag in ('support_internal_sla_breach') then tg.updated end) as tag_internal_breach_at,
        min(case when tg.tag in ('support_external_sla_breach') then tg.updated end) as tag_external_breach_at,
        min(case when tg.tag in ('support_extended_sla_breach') then tg.updated end) as tag_extended_breach_at,
        min(case when tg.tag in ('l2_confirmed') then tg.updated end) as tag_l2_confirmed_at,
        min(case when tg.tag in ('platform_project') then tg.updated end) as tag_platform_project_at,
        min(case when tg.tag in ('assigned_to_isaac') then tg.updated end) as tag_assigned_to_isaac_at,
        min(case when tg.tag in ('assigned_to_layla') then tg.updated end) as tag_assigned_to_layla_at,
        min(case when tg.tag in ('dsat_no_involvement') then tg.updated end) as tag_dsat_no_involvement_at,
        min(case when tg.tag in ('dsat_remediation') then tg.updated end) as tag_dsat_remediation_at,
        min(case when tg.tag in ('deescalate_to_support', 'l1_incorrect_level_raise') then tg.updated end) as tag_l1_incorrect_level_raise_at,
        min(case when tg.tag = 'escalated_to_phone_support' then tg.updated end) as tag_escalated_to_phone_support_at,
        min(case when tg.tag = 'l1_zd_incident' then tg.updated end) as tag_l1_incident_at,
        min(case when tg.tag = 'l1_zd_incident_reviewed' then tg.updated end) as tag_l1_incident_reviewed_at,
        min(case when tg.tag in ('agent_csat_1', 'agent_csat_2', 'agent_csat_3', 'agent_csat_4', 'agent_csat_5') then tg.updated end)
            as tag_agent_csat_at

    from
        zd_tickets_tag_history as tg
    where
        (tg.tag in (
            'sent_to_exp', 'sent_to_payroll', 'claim_ticket', 'escalated_to_payroll', 'escalate_to_kyc', 'escalate_to_emp_exp',
            'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'l2_slack_consult', 'escalated_to_techops',
            'jira_escalated', 'jira_created',
            'escalated_to_mobility', 'l2_escalated_to_payroll', 'l2_escalated_to_mobility', 'l2_escalated_to_hrx',
            'support_internal_sla_breach',
            'escalated_to_l2_support',
            'support_external_sla_breach',
            'support_extended_sla_breach',
            'support_handoff_breach',
            'l2_confirmed',
            'platform_project',
            'deescalate_to_support',
            'l1_incorrect_level_raise',
            'assigned_to_isaac',
            'assigned_to_layla',
            'sent_to_exp',
            'escalate_to_sales',
            'escalate_to_csm',
            'sent_to_csm',
            'escalated_from_support',
            'dsat_no_involvement',
            'dsat_remediation',
            'escalated_to_phone_support',
            'l1_zd_incident',
            'l1_zd_incident_reviewed',
            'escalated_to_fintech',
            'agent_csat_1', 'agent_csat_2', 'agent_csat_3', 'agent_csat_4', 'agent_csat_5'

        ) or tg.tag like 'l1_escalated_to_%' or tg.tag like 'l2_escalated_to_%')
        and tg.is_tagged = true
        and tg.user_id not in (387334646758, 9673283190289)
    group by 1
),

first_escalated_at as (
    select
        tg.ticket_id,
        min(tg.updated) as first_escalated_at
    from
        zd_tickets_tag_history as tg
    where
        (tg.tag in (
            'escalate_to_kyc',
            'escalate_to_emp_exp',
            'sent_to_exp',
            'escalated_to_employee_exp',
            'escalate_to_employee_experience_l1',
            'escalate_to_sales',
            'escalate_to_csm',
            'sent_to_csm',
            'escalated_to_payroll',
            'escalated_to_techops',
            'jira_escalated', 'jira_created', 'jira_solved', 'jira_assignee_updated',
            'pop_request_dlocal',
            'escalated_to_mobility',
            'escalated_to_fintech',
            'l2_slack_consult',
            'l2_escalated_to_payroll',
            'l2_escalated_to_mobility',
            'l2_escalated_to_hrx'
        ) or tg.tag like 'l1_escalated_to_%' or tg.tag like 'l2_escalated_to_%')
        and tg.is_tagged = true
    group by 1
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
        tg.tag_l1_escalated_to_l2_support_at,
        min(case when tfh.updated >= tg.tag_l1_escalated_to_l2_support_at then tfh.updated end) as first_solved_after_escalated_to_l2_support_at

    from tags_inserted_at as tg
        left join {{ ref('stg_zendesk_support_deel__tickets_field_history') }} as tfh
            on tg.ticket_id = tfh.ticket_id
    where
        tg.tag_l1_escalated_to_l2_support_at is not null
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
        when t.via_channel in ('email', 'api', 'web', 'system') and tg.tags_phone_support_ticket = 0 then 'email'
        when t.via_channel = 'api' and tg.tags_phone_support_ticket = 1 then 'voice'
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
    tg.tag_norah as is_norah,
    tg.tag_norah_spam as is_norah_spam,
    tg.tag_csm_email as is_csm_email,
    tg.tag_halp as is_slack_norah,
    tg.tag_cx_escalated as is_cx_escalated,
    tg.tag_cx_escalated_to_fincrime as is_cx_escalated_to_fincrime,
    tg.tag_cx_escalated_to_fintech as is_cx_escalated_to_fintech,
    tg.tag_cx_escalated_to_ex as is_cx_escalated_to_ex,
    tg.tag_cx_escalated_to_external_teams as is_cx_escalated_to_external_teams,
    tg.tag_cx_escalated_to_sales as is_cx_escalated_to_sales,
    tg.tag_cx_escalated_to_csm as is_cx_escalated_to_csm,
    tg.tag_cx_escalated_to_payroll as is_cx_escalated_to_payroll,
    tg.tag_cx_escalated_to_techops as is_cx_escalated_to_techops,
    tg.tag_cx_escalated_to_jira as is_cx_escalated_to_jira,
    tg.tag_cx_escalated_to_dlocal as is_cx_escalated_to_dlocal,
    tg.tag_cx_escalated_to_mobility as is_cx_escalated_to_mobility,
    tg.tag_isaac as is_isaac,
    tg.tag_layla as is_layla,
    tg.tag_client_pod as is_client_pod,
    tg.tag_core_pod as is_core_pod,
    tg.tag_country_pod as is_country_pod,
    tg.tag_reviews_pod as is_reviews_pod,
    tg.tag_long_hold_exit as is_long_hold_exit,
    tg.tag_reopened_by_jira_update as is_reopened_by_jira_update,
    tg.tags_client_churn_risk as has_tag_client_churn_risk,
    tg.tags_csm_to_call_client_or_request_to_call_client as has_tag_csm_to_call_client_or_request_to_call_client,
    tg.tags_upset_client as has_tag_upset_client,
    tg.tags_reviews_no_response_from_user as has_tag_reviews_no_response_from_user,
    tg.tags_dsat_no_involvement as has_tag_dsat_no_involvement,
    tg.tags_dsat_remediation as has_tag_dsat_remediation,
    tg.tags_phone_support_ticket as has_tag_phone_support_ticket,
    tg.tags_country_l2_escalated as has_tag_country_l2_escalated,
    tg.tags_l1_escalated_to_l2_support as has_tag_l1_escalated_to_l2_support,
    tg.tag_poa,
    tg.tag_advance,
    tg.tag_eor_quote,
    tg.tag_eor_amendment,
    tg.tag_eor_quote_and_amendment,
    tg.tags_to_exclude_for_cx,
    tg.tags_non_responsive,
    tg.tags_escalated_from_support,
    tg.tags_deescalate_to_support,
    tg.tags_tier_1,
    tg.tags_tier_2,
    tg.tags_strategic,
    tg.tags_admin_vip,
    tg.tags_admin_reduced_trust,
    tg.tags_client_profiletype,
    tg.tags_employee_profiletype,
    tg.tags_contractor_profiletype,

    case
        when
            tg.tag_isaac = 1
            and tg.tags_client_profiletype = 1
            and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
            then 'Payments PC1'
        when
            tg.tag_layla = 1
            and tg.tags_client_profiletype = 1
            and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
            then 'People PC1'
        when
            tg.tag_isaac = 0
            and tg.tag_layla = 0
            and tg.tags_client_profiletype = 1
            and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
            then 'Platform PC1'
        when
            tg.tag_isaac = 1
            and (tg.tags_employee_profiletype = 1 or tg.tags_contractor_profiletype = 1)
            and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
            then 'Payments PC2'
        when
            tg.tag_layla = 1
            and (tg.tags_employee_profiletype = 1 or tg.tags_contractor_profiletype = 1)
            and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
            then 'People PC2'
        when
            tg.tag_isaac = 0
            and tg.tag_layla = 0
            and (tg.tags_employee_profiletype = 1 or tg.tags_contractor_profiletype = 1)
            and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
            then 'Platform PC2'
        when
            tg.tag_isaac = 1
            and tg.tags_tier_1 = 0
            and tg.tags_tier_2 = 0
            and tg.tags_strategic = 0
            and tg.tags_admin_vip = 0
            and tg.tags_admin_reduced_trust = 0
            then 'Payments PC3'
        when
            tg.tag_layla = 1
            and tg.tags_tier_1 = 0
            and tg.tags_tier_2 = 0
            and tg.tags_strategic = 0
            and tg.tags_admin_vip = 0
            and tg.tags_admin_reduced_trust = 0
            then 'People PC3'
        when
            tg.tag_isaac = 0
            and tg.tag_layla = 0
            and tg.tags_tier_1 = 0
            and tg.tags_tier_2 = 0
            and tg.tags_strategic = 0
            and tg.tags_admin_vip = 0
            and tg.tags_admin_reduced_trust = 0
            then 'Platform PC3'
    end as pod_priority_case,
    tg.tags_fastlane_approved as is_fastlane_approved,
    tg.tags_fastlane_declined as is_fastlane_declined,
    tg.tags_l2_misescalated,
    tg.tags_l2_confirmed,
    tg.tags_frt_is_breached,
    try_cast(tg.ticket_linked_organization_id as integer) as ticket_linked_organization_id,
    tg.tags_escalated_to_phone_support,
    tg.tags_2fa_call_back,
    tg.tags_enterprise,
    case
        when tg.tags_coaching_escalation_unclear_request = 1 then 'Escalation - Unclear request'
        when tg.tags_coaching_escalation_lack_of_investigation = 1 then 'Escalation - Lack of investigation'
        when tg.tags_coaching_escalation_information_available = 1 then 'Escalation - Information available - no escalation needed'
        when tg.tags_coaching_escalation_incorrect_l2 = 1 then 'Escalation - Information available - incorrect L2'
        when tg.tags_coaching_assistance_unclear_request = 1 then 'Assistance - Unclear request'
        when tg.tags_coaching_assistance_lack_of_investigation = 1 then 'Assistance -  Lack of investigation'
        when tg.tags_coaching_assistance_information_available = 1 then 'Assistance - Information available'
    end as ih_reason_coaching_opportunity,
    case
        when tg.tags_enablement_escalation_spekit_missing_unclear_info = 1 then 'Escalation  - Spekit - missing/unclear info'
        when tg.tags_enablement_escalation_l2_process_not_documented = 1 then 'Escalation - L2 process not documented'
        when tg.tags_enablement_escalation_ckb_missing_unclear_info = 1 then 'Escalation - CKB - unclear/missing info'
        when tg.tags_enablement_assistance_spekit_missing_unclear_info = 1 then 'Assistance - Spekit - missing/unnecessary info'
        when tg.tags_enablement_assistance_cbk_missing_unclear_info = 1 then 'Assistance - CKB - unclear/missing info'
        when tg.tags_enablement_assistance_no_defined = 1 then 'Assistance - no defined process '
        when tg.tags_enablement_escalation_opendeel = 1 then 'Escalation - OpenDeel - unclear/missing info'
        when tg.tags_enablement_assistance_opendeel = 1 then 'Assistance - OpenDeel - unclear/missing info'
    end as ih_reason_enablement_opportunity,
    case
        when tg.tags_incorrect_level_raise_country >= 1 then 'Country'
        when tg.tags_incorrect_level_raise_missing_info >= 1 then 'Missing Info'
        when tg.tags_incorrect_level_raise_incorrect_l2 >= 1 then 'Incorrect L2'
        when tg.tags_incorrect_level_raise_info_available >= 1 then 'Info Available'
        when tg.tags_incorrect_level_raise_master_ticket >= 1 then 'Not Linked to Master'
        when tg.tags_incorrect_level_different_team_jira >= 1 then 'JIRA to different Team'
        when tg.tags_cx_open_deel_material >= 1 then 'Answer should be in OD'
    end as incorrect_level_raise_reason,
    case
        when t.group_id = '5788425565329' then 'Credit Control Client Chasers'
        when t.group_id = '1900001077433' and tg.tags_fintech_rfi >= 1 then 'RFIs'
        when t.group_id = '19609455137297' then 'Mobility Sales Processes'
        when t.group_id = '10029852602001' and tg.tags_tax_advice_marketplace >= 1 then 'Tax Advisor Requests'
        when tg.tags_outbound_ticket >= 1 then 'Outbound'
        when
            req.email like '%people20%' or req.email like '%goglobalgeo%' or req.email like '%lemonde-apres%'
            then 'Partner operation with (GoGlobal,LMA, captal)'
        when req.email like '%Automation for Jira%' and leg.last_group_category_ever = 'CSM Scale' then 'Terminations - Scale'
        when tia.tag_jira_escalated_at is not null and leg.last_group_category_ever = 'CSM Scale' then 'Scale - JIRA Escalations'
        when tg.tags_auto_comms_termination_client >= 1 then 'Terminations'
        when tg.tags_employee_onboarding >= 1 or tg.tags_eor_onboarding_2 >= 1 then 'Onboarding'
        when tg.tags_inbound_mobility >= 1 or tg.tags_outbound_mobility >= 1 then 'On Going Visa Comms'
        when tg.tags_pay_in_notifications >= 1 or tg.tags_pay_in_overdue_invoices >= 1 then 'Client Reconciliations'
        when tg.tags_document_dropoff >= 1 then 'Document Dropoff'
        when tg.tags_multi_country_l1_ticket >= 1 then 'Multi Country tickets'
        when tg.tag_cx_escalated >= 1 then 'Support Escalations'
    end as long_process_category,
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
    iff(
        t.created_at <= '2024-01-15', -- check if the date is before january 15th
        case
            when is_norah >= 1 and is_client_pod = 0 then 'norah'
            when is_client_pod >= 1 then 'client'
            when is_layla >= 1 and is_client_pod = 0 then 'country'
            when is_country_pod >= 1 then 'country'
            when is_isaac >= 1 then 'core'
            when is_core_pod >= 1 then 'core'
            when is_reviews_pod >= 1 then 'r&c'
            else 'core'
        end,
        case
            when is_norah >= 1 then 'norah'
            when is_client_pod >= 1 then 'client'
            when is_country_pod >= 1 then 'country'
            when is_core_pod >= 1 then 'core'
            when is_reviews_pod >= 1 then 'r&c'
            else 'core'
        end
    ) as tagged_pod,
    iff(tg.tags_auto_closed >= 1, true, false) as has_autoclosed_tag,
    iff(tg.tags_ai_sentiment >= 1, true, false) as has_ai_sentiment_tag,
    iff(tg.tags_negative_sentiment >= 1, true, false) as has_negative_sentiment_tag,
    iff(tg.tag_cx_escalated_to_slack_consult = 0 or tg.tag_cx_escalated_to_slack_consult is null or tg.tag_cx_escalated >= 1, false, true)
        as has_tag_l2_slack_consult,
    case
        when
            tg.tags_auto_closed = 0
            and inbound_or_outbound = 'inbound'
            and (t.custom_root_cause_support != 'other__random/spam__random/spam' or t.custom_root_cause_support is null)
            and leg.last_group_category_ever in ('L1 Support', 'L2 Support')
            and tg.tag_cx_escalated = 0
            then 'L1'
        when
            tg.tags_auto_closed = 0
            and inbound_or_outbound = 'inbound'
            and (t.custom_root_cause_support != 'other__random/spam__random/spam' or t.custom_root_cause_support is null)
            and leg.last_group_category_ever not in ('L1 Support', 'L2 Support')
            and tg.tags_escalated_from_support >= 1
            then 'L2'
    end as ticket_absorbed_by,
    leg.last_group_category_ever,
    iff(tg.tags_smb_pooled_scale >= 1, true, false) as has_smb_pooled_scale_tag,
    iff(tg.tags_pooled_escale_tx_to_support >= 1, true, false) as has_pooled_scale_tx_to_support_tag,
    iff(tg.tags_smb >= 1, true, false) as has_smb_tag,
    iff(tg.tags_l1_voice_mail >= 1, true, false) as has_l1_voice_mail_tag,
    iff(tg.tags_scheduled_call >= 1, true, false) as has_scheduled_call_tag,
    iff(tg.tags_cx_transfer_to_another_pod >= 1, true, false) as has_cx_transfer_to_another_pod_tag,
    tia.max_escalated_at, --This has all Escalations Stamps
    tia.tag_ticket_claimed_at as claimed_at,
    tia.tag_jira_escalated_at as jira_escalated_at,
    tia.tag_slack_consult_escalated_at as slack_consult_escalated_at,
    tia.tag_l1_escalated_to_l2_support_at as tag_l1_escalated_to_l2_support_at,
    tia2.first_solved_after_escalated_to_l2_support_at,
    tia.tag_last_handoff_at as last_handoff_at,   --- For SOP L2 only
    tia.tag_cx_handoff_to_fintech_at as escalated_to_fintech_at,
    case
        when tia.tag_cx_handoff_to_payroll_at = tia.tag_last_handoff_at then 'Payroll'
        when tia.tag_cx_handoff_to_fincrime_at = tia.tag_last_handoff_at then 'FinCrime'
        when tia.tag_cx_handoff_to_ex_at = tia.tag_last_handoff_at then 'HRX'
        when tia.tag_cx_handoff_to_fintech_at = tia.tag_last_handoff_at then 'Fintech'
        when tia.tag_cx_handoff_to_mobility_at = tia.tag_last_handoff_at then 'Mobility'
    end as handoff_destination,
    tia.tag_handoff_breach_at,
    tia.tag_internal_breach_at,
    tia.tag_external_breach_at,
    tia.tag_extended_breach_at,
    tia.tag_l2_confirmed_at,
    iff(tia.tag_handoff_breach_at is not null, true, false) as is_handoff_breached,
    iff(tia.tag_internal_breach_at is not null, true, false) as is_internally_breached,
    iff(tia.tag_external_breach_at is not null, true, false) as is_externally_breached,
    iff(tia.tag_extended_breach_at is not null, true, false) as is_extendedly_breached,
    iff(tia.tag_l2_confirmed_at is not null, true, false) as is_l2_handoff_confirmed,
    iff(tia.tag_platform_project_at < coalesce(tia.tag_assigned_to_isaac_at, tia.tag_assigned_to_layla_at), true, false)
        as was_first_assigned_to_platform_and_internally_escalated,
    case
        when tia.tag_platform_project_at < tia.tag_assigned_to_isaac_at and tia.tag_assigned_to_layla_at is null then 'isaac'
        when tia.tag_platform_project_at < tia.tag_assigned_to_isaac_at and tia.tag_assigned_to_isaac_at > tia.tag_assigned_to_layla_at then 'isaac'
        when tia.tag_platform_project_at < tia.tag_assigned_to_layla_at and tia.tag_assigned_to_isaac_at is null then 'layla'
        when tia.tag_platform_project_at < tia.tag_assigned_to_layla_at and tia.tag_assigned_to_layla_at > tia.tag_assigned_to_isaac_at then 'layla'
    end as platform_internally_escalated_to,
    tia.tag_platform_project_at,
    tia.tag_dsat_no_involvement_at,
    tia.tag_dsat_remediation_at,
    tia.tag_l1_incorrect_level_raise_at,
    tia.tag_escalated_to_phone_support_at,
    tia.tag_l1_incident_at,
    tia.tag_l1_incident_reviewed_at,
    tia.tag_agent_csat_at,

    feg.first_group_ever,
    seg.second_group_ever,
    leg.last_group_ever,
    eleg.last_group_ever as escalated_ticket_last_group_ever,
    coalesce(eleg.last_group_ever, leg.last_group_ever) as last_group_ever_incl_escalated_ticket,
    ewh.hrx_form_sla_breached_explain_what_happened,
    wwb.hrx_form_why_was_sla_breached,

    iff(tg.tag_cx_escalated_to_external_teams > 0, fet.first_escalated_at, null) as first_escalated_at,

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
    left join norah_spam_tagged_or_csm as tg
        on t.ticket_id = tg.ticket_id
    left join first_escalated_at as fet
        on t.ticket_id = fet.ticket_id
    left join all_tags_aggregated as tags
        on t.ticket_id = tags.ticket_id
    left join tags_inserted_at as tia
        on t.ticket_id = tia.ticket_id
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
where tg.tags_sunshine_error1201 = 0 or tg.tags_sunshine_error1201 is null









-- IDs


-- Strings


-- Numerics


-- Booleans


-- Dates


-- Timestamps


-- Semi-structured data

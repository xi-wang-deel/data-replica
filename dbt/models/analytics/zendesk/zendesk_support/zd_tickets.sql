{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with deel_decision_on_root_cause as (
    select
        t.ticket_id,
        max(iff(t.field_name = '1900004961013', t.value, null)) as deel_advance_decision,
        max(iff(t.field_name = '1900004963053', t.value, null)) as poa_decision,
        max(iff(t.field_name = 'EOR Quotes - Root Cause', t.value, null)) as eor_quote_decision, -- is a custom_field, already joined in field_history
        max(iff(t.field_name = 'Product Area', t.value, null)) as product_area,
        max(iff(t.field_name = 'What is your request or inquiry related to?', t.value, null)) as request_type
    from
        {{ ref('zd_tickets_field_history') }} as t
    where t.field_name in ('1900004961013', '1900004963053', 'EOR Quotes - Root Cause', 'Product Area', 'What is your request or inquiry related to?')
        and t.is_update_active = 'Yes'
    group by 1
),

norah_spam_tagged_or_csm as (
    select
        tg.ticket_id,
        sum(case when tg.tag = 'norah' then 1 else 0 end) as tag_norah,
        sum(case when tg.tag = 'norahspm' then 1 else 0 end) as tag_norah_spam,
        sum(case when tg.tag = 'csm_email' then 1 else 0 end) as tag_csm_email,
        sum(case when tg.tag = 'halp' then 1 else 0 end) as tag_halp,
        sum(case when tg.tag in ('escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated') then 1 else 0 end) as tag_cx_escalated,
        sum(case when tg.tag = 'escalate_to_kyc' then 1 else 0 end) as tag_cx_escalated_to_fincrime,
        sum(case when tg.tag in ('escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1') then 1 else 0 end) as tag_cx_escalated_to_ex,
        sum(case when tg.tag in ('escalated_to_payroll', 'escalated_to_employee_exp') then 1 else 0 end) as tag_cx_escalated_l1_to_l2,
        sum(case when tg.tag = 'escalate_to_sales' then 1 else 0 end) as tag_cx_escalated_to_sales,
        sum(case when tg.tag in ('escalate_to_csm', 'sent_to_csm') then 1 else 0 end) as tag_cx_escalated_to_csm,
        sum(case when tg.tag = 'escalated_to_payroll' then 1 else 0 end) as tag_cx_escalated_to_payroll,
        sum(case when tg.tag = 'jira_escalated' then 1 else 0 end) as tag_cx_escalated_to_jira,
        sum(case when tg.tag = 'assigned_to_isaac' then 1 else 0 end) as tag_isaac,
        sum(case when tg.tag = 'assigned_to_layla' then 1 else 0 end) as tag_layla,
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
        sum(case when tg.tag in ('deescalate_to_support') then 1 else 0 end) as tags_deescalate_to_support,

        sum(case when tg.tag in ('tier_1') then 1 else 0 end) as tags_tier_1,
        sum(case when tg.tag in ('tier_2') then 1 else 0 end) as tags_tier_2,
        sum(case when tg.tag in ('strategic') then 1 else 0 end) as tags_strategic,
        sum(case when tg.tag in ('admin_vip') then 1 else 0 end) as tags_admin_vip,
        sum(case when tg.tag in ('admin_reduced_trust') then 1 else 0 end) as tags_admin_reduced_trust,
        sum(case when tg.tag in ('client_profiletype') then 1 else 0 end) as tags_client_profiletype,
        sum(case when tg.tag in ('employee_profiletype') then 1 else 0 end) as tags_employee_profiletype,
        sum(case when tg.tag in ('contractor_profiletype') then 1 else 0 end) as tags_contractor_profiletype

    from
        {{ source('zendesk_support', 'ticket_tag') }} as tg
    where tg.tag in ('norah', 'norahspm', 'csm_email', 'halp', 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'assigned_to_isaac', 'assigned_to_layla', 'long_hold_exit', 'reopened_by_jira_update',
                    'poa_verification', 'deel_advance', 'quote_requested', 'amendment_requested', 'account__log_in__2fa_reset', 'other__user_is_non-responsive_from_the_initial_message', 'claim_ticket', 'escalated_from_support', 'deescalate_to_support', 'tier_1', 'tier_2', 'strategic', 'admin_vip', 'admin_reduced_trust', 'client_profiletype', 'employee_profiletype', 'contractor_profiletype')
    group by 1
),

tags_inserted_at as (
    select tg.ticket_id,
           min(case when tg.tag in ('escalated_to_payroll') then tg.updated end) as tag_cx_handoff_to_payroll_at,
           min(case when tg.tag in ('escalate_to_kyc') then tg.updated end) as tag_cx_handoff_to_fincrime_at,
           min(case when tg.tag in ('escalate_to_emp_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1') then tg.updated end) as tag_cx_handoff_to_ex_at,
           min(case when tg.tag in ('escalate_to_emp_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalated_to_payroll', 'escalate_to_kyc') then tg.updated end) as tag_last_handoff_at,
           min(case when tg.tag in ('claim_ticket') then tg.updated end) as tag_ticket_claimed_at,
           min(case when tg.tag in ('jira_escalated') then tg.updated end) as tag_jira_escalated_at,
           min(case when tg.tag in ('escalate_to_kyc', 'escalate_to_emp_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalated_to_payroll', 'jira_escalated') then tg.updated end) as max_escalated_at,
           min(case when tg.tag in ('support_handoff_breach') then tg.updated end) as tag_handoff_breach_at,
           min(case when tg.tag in ('support_internal_sla_breach') then tg.updated end) as tag_internal_breach_at,
           min(case when tg.tag in ('support_external_sla_breach') then tg.updated end) as tag_external_breach_at,
           min(case when tg.tag in ('support_extended_sla_breach') then tg.updated end) as tag_extended_breach_at,
           min(case when tg.tag in ('l2_confirmed') then tg.updated end) as tag_l2_confirmed_at

    from {{ source('zendesk_support', 'ticket_tag_history') }} as tg
    where tg.tag in ('sent_to_exp', 'sent_to_payroll', 'claim_ticket', 'escalated_to_payroll', 'escalate_to_kyc', 'escalate_to_emp_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'jira_escalated', 'support_internal_sla_breach', 'support_external_sla_breach', 'support_extended_sla_breach', 'support_handoff_breach', 'l2_confirmed')
    and tg.tagged = true
    and tg.user_id not in (387334646758, 9673283190289)
    group by 1
),

root_cause_input as (
    select
        tfh.ticket_id,
        tfh.value as last_chat_load_root_cause,
        case
            when tfh.value in ('product_general__partnership_offerrings__partnership_offering',
                                'product_general__demo_call__scheduling_a_demo_call_-_emea',
                                'product_general__demo_call__scheduling_a_demo_call_-_nam_/_latam',
                                'product_general__demo_call__scheduling_a_demo_call_-_apac',
                                'product_general__referrals_functionality__general_information_or_question',
                                'product_general__referrals_functionality__feedback/request',
                                'product_general__referrals_functionality__other') then 'Growth'
            when tfh.value in ('account__contractor_setup__account_verification',
                                'account__contractor_setup__general_information_or_questions',
                                'account__log_in__2fa_reset',
                                'account__contractor_setup__compliance_documents',
                                'account__contractor_setup__changing_personal_details',
                                'account__log_in__other',
                                'account__client_setup__edd_verification',
                                'account__log_in__password_reset_issues',
                                'account__general__email_verification',
                                'account__log_in__system_downtime',
                                'account__verifications__client_edd_verification',
                                'account__verifications__contractor_verification__details_on_existing_manual_verification_request',
                                'account__verifications__contractor_verification__failed_veriff_verification',
                                'account__verifications__contractor_verification__general_verification_related_questions',
                                'account__verifications__contractor_verification__unable_to_submit_manual_verification',
                                'account__general__email_change',
                                'compliance__edd_2',
                                'compliance__kyc_approval',
                                'other__soc2_and_soc3_request',
                                'compliance__edd_1',
                                'compliance__client_verification___edd2',
                                'account__general__possible_account_take_over') then 'Onboarding'
            when tfh.value in ('product_general__taxes__general_information',
                                'account__general__delete_account',
                                'product_general__taxes__1099_inquiry_/_submission',
                                'product_general__taxes__other',
                                'account__other__other',
                                'account__client_setup__setting_up_teams',
                                'account__contractor_setup__changing_account_type',
                                'account__client_setup__setting_permissions_for_team_members',
                                'account__client_setup__changing_personal/company_details',
                                'product_general__notifications__other',
                                'product_general__notifications__general_info/changes_to_notification_settings',
                                'product_general__taxes__feedback/request',
                                'product_general__taxes__form_type_change',
                                'product_general__taxes__incorrect_amount_on_display',
                                'product_general__notifications__feedback/request',
                                'product_general__notifications__remove_from_mailing_list',
                                'contractor_contracts___background_check_request',
                                'contractor_contracts__setup__filling_the_tax_forms') then 'Platform'
            when tfh.value in ('account__general__other',
                                'product_general__other__other',
                                'product_general__general_info__job/career_options',
                                'product_general__general_info__country_availibility',
                                'product_general__general_info__service_fees_inquiry',
                                'account__general__feedback/request',
                                'product_general__insurance__general_information_or_questions',
                                'product_general__insurance__other',
                                'product_general__insurance__not_able_to_request_a_quote',
                                'other__random/spam__random/spam',
                                'other__duplicate_conversation__duplicate_conversation',
                                'product_general__general_info__general') then 'Other'
            when tfh.value in ('contractor_contracts__managing__equipment_agreements',
                                'contractor_contracts__managing__stock_options',
                                'eor__employee__stock_options',
                                'contractor_contracts__managing__dpa_agreements',
                                'contractor_contracts__managing__upgrade_to_deel_premium',
                                'contractor_contracts__setup__deel_premium_-_general_questions_and_information',
                                'product_general__perks__code_not_working',
                                'product_general__perks__general_question_on_an_active_perk',
                                'product_general__perks__other',
                                'integrations__hofy__equipment_questions',
                                'integrations__hofy__requesting_equipment',
                                'integrations__hofy__returning_equipment',
                                'integrations__hofy__invoices',
                                'integrations__hofy__hofy_support',
                                'integrations__wework__wework_questions') then 'Extra'
            when tfh.value in ('contractor_contracts__managing__contract_list_buttons_and_ui',
                                'product_general__reports__general_information',
                                'product_general__reports__issue_with_an_exisitng_report',
                                'product_general__reports__other',
                                'product_general__reports__feedback/request') then 'HRIS'
            when tfh.value in ('global_payroll__legal',
                                'global_payroll__payroll___payments',
                                'global_payroll__employee_onboarding',
                                'global_payroll__documentation_collection',
                                'global_payroll__country_specific',
                                'global_payroll__general_inquiry',
                                'global_payroll__reports___adjustments') then 'Payroll'
            when tfh.value in ('payments__client_payments__setting_up_a_payment_method',
                                'payments__deel_advance__other',
                                'payments__early_withdrawal__feedback/request',
                                'payments__early_withdrawal__fees_mismatch',
                                'payments__client_payments__feedback/request',
                                'payments__deel_advance__request_status_/_rejection_reason',
                                'payments__deel_advance__feedback/request',
                                'payments__contractor_withdrawals__estimate_for_payment_to_be_on_balance__client_paid_late',
                                'payments__client_payments__auto-payment_issues',
                                'payments__deel_advance__general_information',
                                'payments__client_payments__overdue_payments_issues',
                                'payments__deel_advance__repayment_issues',
                                'payments__client_payments__payment_amount_inquiry',
                                'payments__client_payments__general_information_of_payments_on_deel',
                                'payments__early_withdrawal__general_information',
                                'payments__early_withdrawal__eligibility_issues',
                                'payments__client_payments__refunds',
                                'payments__client_payments__other',
                                'payments__client_payments__failed_payment_/_payment_issue',
                                'payments__client_payments__receipt_issues/questions',
                                'payments__early_withdrawal__other') then 'Pay-in'
            when tfh.value in ('payments__contractor_withdrawals__setting_up_a_withdrawal_-_payoneer',
                                'payments__deel_card__card_delivery',
                                'payments__deel_card__card_verification_issues',
                                'payments__deel_card__transactions_issues',
                                'payments__contractor_withdrawals__withdrawal_issue_-_dlocal',
                                'payments__contractor_withdrawals__withdrawal_issue_-_wise',
                                'payments__contractor_withdrawals__withdrawal_issue_-_jpm',
                                'payments__contractor_withdrawals__withdrawal_issue_-_payoneer',
                                'payments__contractor_withdrawals__withdrawal_eta_-_paypal',
                                'payments__contractor_withdrawals__withdrawal_eta_-_payoneer',
                                'payments__contractor_withdrawals__setting_up_a_withdrawal_-_general_info',
                                'payments__contractor_withdrawals__fees_or_rates_questions/issues',
                                'payments__contractor_withdrawals__setting_up_a_withdrawal_-_wise',
                                'payments__contractor_withdrawals__withdrawal_eta_-_coinbase',
                                'payments__contractor_withdrawals__withdrawal_eta_-_revolut',
                                'payments__contractor_withdrawals__feedback/request',
                                'payments__contractor_withdrawals__withdrawal_issue_-_general_info',
                                'payments__contractor_withdrawals__mt103_request',
                                'payments__deel_card__cancel_card',
                                'payments__deel_card__other',
                                'payments__deel_card__general_information',
                                'payments__contractor_withdrawals__withdrawal_eta_-_wise',
                                'payments__contractor_withdrawals__estimate_for_payment_to_be_on_balance__before_payday',
                                'payments__contractor_withdrawals__setting_up_a_withdrawal_-_coinbase',
                                'payments__deel_card__feedback/request',
                                'payments__deel_card__refund_did_not_arrive_to_wallet',
                                'payments__contractor_withdrawals__other',
                                'payments__contractor_withdrawals__setting_up_a_withdrawal_-_paypal',
                                'payments__contractor_withdrawals__swift_changes__inquiry',
                                'payments__contractor_withdrawals__withdrawal_issue_-_revolut',
                                'payments__contractor_withdrawals__setting_up_a_withdrawal_-_revolut',
                                'payments__contractor_withdrawals__withdrawal_eta_-_dlocal',
                                'payments__contractor_withdrawals__withdrawal_issue_-_coinbase',
                                'payments__contractor_withdrawals__setting_up_a_withdrawal_-_bank_transfer',
                                'payments__contractor_withdrawals__withdrawal_cancellation',
                                'payments__deel_card__funds_missing_from_wallet',
                                'payments__contractor_withdrawals__withdrawal_issue_-_paypal',
                                'payments__contractor_withdrawals__withdrawal_eta_-_general_info',
                                'payments__contractor_withdrawals__withdrawal_eta_-_jpm') then 'Pay-out'
            when tfh.value in ('payments__other__other', 'payments__contractor_withdrawals__estimate_for_payment_to_be_on_balance') then 'Payments'
            when tfh.value in ('customer_success__termination_status') then 'Contracts Core'
            when tfh.value ilike 'integrations%' then 'Integrations'
            when tfh.value ilike 'contract%' then 'Contracts Core'
            when tfh.value ilike 'eor%' then 'EOR'
            else 'Other'
        end as root_cause_team,
        tfh.updated as last_root_cause_date
    from
        {{ source('zendesk_support', 'ticket_field_history') }} as tfh
    where
        tfh.field_name = '360026775198'
        and tfh.value is not null
        and tfh.value != ''
        qualify row_number() over(partition by tfh.ticket_id order by tfh.updated desc) = 1
),

first_ever_group as (
     select
        t.ticket_id,
        t.value as first_group_id
    from {{ source('zendesk_support', 'ticket_field_history') }} as t
    where t.field_name = 'group_id'
    qualify row_number() over(partition by t.ticket_id order by t.updated asc) = 1
),

second_ever_group as (
     select
        t.ticket_id,
        t.value as second_group_id
    from {{ source('zendesk_support', 'ticket_field_history') }} as t
    where t.field_name = 'group_id'
    qualify row_number() over(partition by t.ticket_id order by t.updated asc) = 2
),

ticket_form as (
    select
        tf.id as form_id,
        case
            when tf.name in ('Employee Experience', 'HR Experience') then 'HR Experience'
            else tf.name
        end as form_name
    from {{ source('zendesk_support', 'ticket_form_history') }} as tf
group by 1, 2
),

last_comment as (
    select
        ticket_id,
        max(case when comment_author_role = 'Agent' and public = true then created end) as last_agent_comment_created_at,
        max(case when comment_author_role = 'Requester' and public = true then created end) as last_requestor_comment_created_at,
        max(case when is_employee_experience = true and public = true then created end) as last_employee_experience_comment_created_at,
        max(case when is_payroll = true and public = true then created end) as last_payroll_comment_created_at,
        max(case when is_customer_support = true and public = true then created end) as last_customer_support_comment_created_at
    from {{ ref('zd_tickets_comment') }}
    group by 1
),

deel_users as (
    select u.id
    from {{ ref('zd_users') }} u
    left join {{ ref('zd_groups_members') }} gm on u.id = gm.user_id
    where gm.id is not null
    group by 1
),

zd_profile_type as (
    select pt.ticket_id,
        listagg(distinct split_part(pt.value, '_', 1), ', ') within group (order by split_part(pt.value, '_', 1)) as zd_profile_type
    from
        {{ source('zendesk_support', 'ticket_field_profile_type') }} as pt
    group by 1
),

admin_tag as (
    select atg.ticket_id,
        listagg(distinct atg.value, ', ') within group (order by atg.value) as admin_tag
    from
        {{ source('zendesk_support', 'ticket_field_admin_tag') }} as atg
    group by 1
),

sf_tier as (
    select sft.ticket_id,
        listagg(distinct sft.value, ', ') within group (order by sft.value) as sf_tier
    from
        {{ source('zendesk_support', 'ticket_field_sf_customer_tier') }} as sft
    group by 1
),

sf_team_size as (
    select sfz.ticket_id,
           listagg(distinct sfz.value, ', ') within group (order by sfz.value) as sf_team_size
    from
        {{ source('zendesk_support', 'ticket_field_sf_team_size_category') }} as sfz
        group by 1
),

zd_jira_incorrectly_escalated as (
    select
        jl.ticket_id,
        jl.was_incorrectly_escalated
    from
        {{ ref('zd_jira_links')}} as jl
    where jl.was_incorrectly_escalated = 'true'
    group by 1, 2
),

zd_with_jira_done as (
    select
        jl.ticket_id,
        sum(case when jl.status_category != 'Done' then 1 else 0 end) as zd_has_active_jira_issues
    from
        {{ ref('zd_jira_links')}} as jl
    group by 1
),

zd_jira_team_owner as (
     select
        jl.ticket_id,
        jl.team_owning_the_request
    from {{ ref('zd_jira_links')}} as jl
    where jl.team_owning_the_request is not null
    qualify row_number() over(partition by jl.ticket_id order by jl.jira_link_updated_at asc) = 1
),

first_escalated_at as (
    select
        tg.ticket_id,
        min(tg.updated) as first_escalated_at
    from
        raw.zendesk_support.ticket_tag_history as tg
    where tg.tag in ('escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'jira_escalated', 'escalated_from_support')
    and tg.tagged = true
    group by 1
),

tags as (
    select tg.ticket_id,
        listagg(distinct tg.tag, ', ') within group (order by tg.tag) as tags
    from
        {{ source('zendesk_support', 'ticket_tag') }} as tg
    group by 1
),

zd_all_metrics_events as (
    select
        ticket_id,
        count(case when metric = 'agent_work_time' and sla_breached_at is not null then ticket_id end) as count_agent_work_time_breach,
        count(case when metric = 'reply_time' and sla_breached_at is not null and instance_id = 1 then ticket_id end) as count_first_reply_time_breach,
        count(case when metric = 'reply_time' and sla_breached_at is not null and instance_id != 1 then ticket_id end) as count_next_reply_time_breach,
        max(case when metric = 'agent_work_time' and sla_breached_at is not null then sla_breached_at end) as agent_work_time_breached_at,
        max(case when metric = 'reply_time' and sla_breached_at is not null and instance_id = 1 then sla_breached_at end) as first_reply_time_breached_at,
        max(case when metric = 'reply_time' and sla_breached_at is not null and instance_id != 1 then sla_breached_at end) as next_reply_time_breached_at,
        max(case when metric = 'agent_work_time' and sla_breached_at is not null then sla_name end) as agent_work_time_sla_name,
        max(case when metric = 'reply_time' and sla_breached_at is not null and instance_id = 1 then sla_name end) as first_reply_time_sla_name,
        max(case when metric = 'reply_time' and sla_breached_at is not null and instance_id != 1 then sla_name end) as next_reply_time_sla_name
    from {{ ref('zd_slas') }}
    group by 1
),

eor_onboarding_dimensions as (
    select
        fl.invited_employee_email,
        fl.created_at,
        fl.deel_countersigned_ea_timestamp,
        fl.updated_at
    from {{ ref('base_eor_employee_onboarding_flows') }} fl
    qualify
        row_number() over(partition by fl.invited_employee_email order by fl.created_at desc) = 1
),

base as (

    select
        distinct
        tic.id,
        tic.allow_channelback,
        tic.assignee_id,
        tic.brand_id,
        tic.created_at,
        case
            when extract('minute', tic.created_at) >= 30 then time(date_trunc('hour', tic.created_at)) + interval '30 minute'
            else time(date_trunc('hour', tic.created_at))
        end as created_half_interval,
        tic.description,
        tic.due_at,
        tic.external_id,
        tic.forum_topic_id,
        tic.group_id,
        tic.has_incidents,
        tic.is_public,
        tic.updated_at,
        tic.organization_id,
        tic.priority,
        tic.problem_id,
        tic.recipient,
        tic.requester_id,
        tic.status,
        tic.subject,
        tic.submitter_id,
        ur.name as submitter_name,
        ur.role as submitter_role,
        iff(ur.role = 'agent', true, false) as is_submitter_agent,
        ur.email as submitter_email,
        case
            when tf.form_name = 'Support Internal requests' and ur.role = 'agent'
            then ur.support_team_lead
        end as internal_help_requester_team_lead,
        case
            when tf.form_name = 'Support Internal requests' and ur.role = 'agent'
            then ur.pod_affiliation
        end as internal_help_requester_pod,
        ur.agent_cohort as internal_help_requester_cohort,
        ur.agent_cohort_starting_flag as internal_help_requester_cohort_starting_flag,
        iff(tic.created_at > ur.agent_cohort_starting_flag, true, false) as internal_help_requester_cohort_flag,
        tic.ticket_form_id,
        tf.form_name,
        tic.type,
        tic.url,
        tic.via_channel,
        tic.via_source_from_id,
        tic.via_source_from_title,
        tic.via_source_rel,
        tic.custom_root_cause_employee_experience_,
        tic.custom_root_cause_support,
        tic.custom_role,
        tic.custom_jira_active_,
        tic.custom_issue_type,
        tic.custom_manual_kyc_root_cause,
        tic.custom_country,
        tic.custom_new_kyc_request_root_cause,
        tic.custom_sunshine_user_id,
        tic.custom_sunshine_conversation_id,
        tic.custom_employee_country,
        tic.custom_support_internal_help_request_type,
        tic.custom_team as opening_team_identity,
        tic.custom_what_is_your_request_or_inquiry_related_to_,
        tic.custom_why_did_the_user_reach_out,
        tic.custom_ex_escalated_ticket,
        tic.custom_ticket_escalated_from,
        tic.custom_fin_crime_escalated_ticket,
        tic.custom_payroll_escalated_ticket,
        tic.custom_legal_escalated_ticket,
        tic.custom_mobility_escalated_ticket,
        tic.custom_global_payroll_escalated_ticket,
        coalesce(tic.custom_ex_escalated_ticket, tic.custom_fin_crime_escalated_ticket, tic.custom_payroll_escalated_ticket, tic.custom_payroll_escalated_ticket, tic.custom_legal_escalated_ticket, tic.custom_mobility_escalated_ticket, custom_ticket_escalated_from ) as escalated_side_ticket,
        tic.custom_escalator_id,
        tic.custom_side_ticket_id,
        tic.custom_domain,
        case
            when tf.form_name = 'Support Internal requests' and tic.external_id is not null
            then nullif(substring(tic.external_id, position('ticket:', tic.external_id) + 7),'')
        end as internal_request_original_ticket_id,

        ur4.name as escalator_name,
        ur4.support_team_lead as escalator_team_lead,
        ur4.pod_affiliation as escalator_pod,
        ur4.user_age as escalator_age,
        ur4.agent_cohort as escalator_cohort,
        ur4.agent_cohort_starting_flag as escalator_cohort_starting_flag,
        iff(tic.created_at > ur4.agent_cohort_starting_flag, true, false) as escalator_cohort_flag,

        dar.deel_advance_decision,
        dar.poa_decision,
        dar.eor_quote_decision,
        iff(dar.deel_advance_decision ilike '%approved%', true, false) as is_deel_advance_approved,
        iff(dar.poa_decision ilike '%approved%', true, false) as is_poa_approved,
        iff(dar.eor_quote_decision ilike '%approved%', true, false) as is_eor_quote_approved,
        dar.product_area,

        ---Simplesat CX & ZD integration
        coalesce(ur3.name, ur2.name, tic.custom_agent_owning_csat) as custom_agent_owning_csat,
        coalesce(ur3.support_team_lead, ur2.support_team_lead) as csat_agent_team_lead,
        coalesce(ur3.pod_affiliation, ur2.pod_affiliation) as csat_agent_pod,
        coalesce(ur3.user_age, ur2.user_age) as csat_agent_age,
        coalesce(ur3.agent_cohort, ur2.agent_cohort) as csat_agent_cohort,
        coalesce(ur3.agent_cohort_starting_flag, ur2.agent_cohort_starting_flag) as csat_cohort_starting_flag,
        iff(tic.created_at > coalesce(ur3.agent_cohort_starting_flag, ur2.agent_cohort_starting_flag), true, false) as csat_agent_cohort_flag,
        coalesce(ss.agent_csta_reason, tic.custom_csat_reason) as custom_csat_reason,
        coalesce(ss.agent_resolution, tic.custom_agent_resolution) as custom_agent_resolution,
        coalesce(ss.other_feedback, tic.custom_other_feedback) as custom_other_feedback,
        coalesce(ss.follow_up_answer, tic.custom_agent_csat_followup) as custom_agent_csat_followup,
        coalesce(ss.agent_csat_score,
                    iff(tic.custom_agent_csat_score = 'agent_csat_1',1,null),
                    iff(tic.custom_agent_csat_score = 'agent_csat_2',2,null),
                    iff(tic.custom_agent_csat_score = 'agent_csat_3',3,null),
                    iff(tic.custom_agent_csat_score = 'agent_csat_4',4,null),
                    iff(tic.custom_agent_csat_score = 'agent_csat_5',5,null)
                )::int as custom_agent_csat_score,
        coalesce(ss.deel_csat,
                    iff(tic.custom_deel_cs_csat_score = 'agent_csat_1',1,null),
                    iff(tic.custom_deel_cs_csat_score = 'agent_csat_2',2,null),
                    iff(tic.custom_deel_cs_csat_score = 'agent_csat_3',3,null),
                    iff(tic.custom_deel_cs_csat_score = 'agent_csat_4',4,null),
                    iff(tic.custom_deel_cs_csat_score = 'agent_csat_5',5,null)
                )::int as custom_deel_cs_csat_score,
        coalesce(ss.agent_empathy_score,
                    iff(tic.custom_agent_empathy_score = 'agent_csat_1',1,null),
                    iff(tic.custom_agent_empathy_score = 'agent_csat_2',2,null),
                    iff(tic.custom_agent_empathy_score = 'agent_csat_3',3,null),
                    iff(tic.custom_agent_empathy_score = 'agent_csat_4',4,null),
                    iff(tic.custom_agent_empathy_score = 'agent_csat_5',5,null)
                )::int as custom_agent_empathy_score,

      ---Simplesat HRX & ZD integration
        sshrx.agent_csat_score as hrx_csat_score,
        sshrx.follow_up_answer as hrx_csat_follow_up_answer,
        sshrx.ticket_team_member_name as hrx_csat_agent_name,
        sshrx.ticket_team_member_email as hrx_csat_agent_email,

        --Tickets tagging for different flows
        tg.tag_norah as is_norah,
        tg.tag_norah_spam as is_norah_spam,
        tg.tag_csm_email as is_csm_email,
        tg.tag_halp as is_slack_norah,
        tg.tag_cx_escalated as is_cx_escalated,
        tg.tag_cx_escalated_to_fincrime as is_cx_escalated_to_fincrime,
        tg.tag_cx_escalated_to_ex as is_cx_escalated_to_ex,
        tg.tag_cx_escalated_l1_to_l2 as is_cx_escalated_l1_to_l2,
        tg.tag_cx_escalated_to_sales as is_cx_escalated_to_sales,
        tg.tag_cx_escalated_to_csm as is_cx_escalated_to_csm,
        tg.tag_cx_escalated_to_payroll as is_cx_escalated_to_payroll,
        tg.tag_cx_escalated_to_jira as is_cx_escalated_to_jira,
        tg.tag_isaac as is_isaac,
        tg.tag_layla as is_layla,
        tg.tag_long_hold_exit as is_long_hold_exit,
        tg.tag_reopened_by_jira_update as is_reopened_by_jira_update,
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
            when tg.tag_isaac = 1 and tg.tags_client_profiletype = 1 and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
            then 'Payments PC1'
            when tg.tag_layla = 1 and tg.tags_client_profiletype = 1 and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
            then 'People PC1'
            when tg.tag_isaac = 0 and tg.tag_layla = 0 and tg.tags_client_profiletype = 1 and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
            then 'Platform PC1'
            when tg.tag_isaac = 1 and (tg.tags_employee_profiletype = 1 or tg.tags_contractor_profiletype = 1) and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
            then 'Payments PC2'
            when tg.tag_layla = 1 and (tg.tags_employee_profiletype = 1 or tg.tags_contractor_profiletype = 1) and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
            then 'People PC2'
            when tg.tag_isaac = 0 and tg.tag_layla = 0 and (tg.tags_employee_profiletype = 1 or tg.tags_contractor_profiletype = 1) and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
            then 'Platform PC2'
            when tg.tag_isaac = 1 and tg.tags_tier_1 = 0 and tg.tags_tier_2 = 0 and tg.tags_strategic = 0 and tg.tags_admin_vip = 0 and tg.tags_admin_reduced_trust = 0
            then 'Payments PC3'
            when tg.tag_layla = 1 and tg.tags_tier_1 = 0 and tg.tags_tier_2 = 0 and tg.tags_strategic = 0 and tg.tags_admin_vip = 0 and tg.tags_admin_reduced_trust = 0
            then 'People PC3'
            when tg.tag_isaac = 0 and tg.tag_layla = 0  and tg.tags_tier_1 = 0 and tg.tags_tier_2 = 0 and tg.tags_strategic = 0 and tg.tags_admin_vip = 0 and tg.tags_admin_reduced_trust = 0
            then 'Platform PC3'
        end as pod_priority_case,

        iff(tg.tags_deescalate_to_support = 1 or zdes.was_incorrectly_escalated = 'true', true, false) as was_incorrectly_escalated,

        iff(tic.status = 'hold' and zdji.zd_has_active_jira_issues = 0, true, false ) as zd_on_hold_with_jira_escalated_already_closed,

        substring(tic.description, position('Amount: **', tic.description) + 10, position('USD', tic.description) + -11) as advance_amount,
        substring(tic.description, position('Contract ID', tic.description) + 15, 7) as quote_contract_id,
        --substring(tic.description, position('Client email', tic.description) + 15, position('**Client country:', tic.description) +10) as quote_client_email,

        g.name as first_group_ever,
        sg.name as second_group_ever,
        ab.enduser_abandoned_after_5m_frt,

        case
            when datediff('day',tic.created_at,current_date()) > 30 then ' 30 days +'
            else to_char(tic.created_at,'yyyy-mm-dd')
        end as created_date_category,
        rci.last_chat_load_root_cause,
        rci.root_cause_team,
        rci.last_root_cause_date,
        lc.last_agent_comment_created_at,
        lc.last_requestor_comment_created_at,
        lc.last_employee_experience_comment_created_at,
        lc.last_payroll_comment_created_at,
        lc.last_customer_support_comment_created_at,
        dar.request_type,
        iff(is_submitter_agent = true, 'outbound', 'inbound') as inbound_or_outbound,
        pt.zd_profile_type,
        atg.admin_tag,
        sft.sf_tier,
        sfz.sf_team_size,
        fet.first_escalated_at,
        tags.tags,
        tia.max_escalated_at, --This has all Escalations Stamps
        tia.tag_ticket_claimed_at as claimed_at,
        tia.tag_jira_escalated_at as jira_escalated_at,
        jto.team_owning_the_request as jira_escalated_team_owner,
        tia.tag_last_handoff_at as last_handoff_at,   --- For SOP L2 only
        case
            when tia.tag_cx_handoff_to_payroll_at = tia.tag_last_handoff_at then 'Payroll'
            when tia.tag_cx_handoff_to_fincrime_at = tia.tag_last_handoff_at then 'FinCrime'
            when tia.tag_cx_handoff_to_ex_at = tia.tag_last_handoff_at then 'EX'
        end as handoff_destination,
        case
            when handoff_destination is not null and last_handoff_at < (current_timestamp() - interval '27 hours') and tsd.hold_status_duration_hours > 24 then true   --27hs cause of GMT time
        end as is_delayed_handoff,
        tsd.hold_status_duration_hours,
        tag_handoff_breach_at,
        tag_internal_breach_at,
        tag_external_breach_at,
        tag_extended_breach_at,
        tag_l2_confirmed_at,
        iff(tia.tag_handoff_breach_at is not null, true, false) as is_handoff_breached,
        iff(tia.tag_internal_breach_at is not null, true, false) as is_internally_breached,
        iff(tia.tag_external_breach_at is not null, true, false) as is_externally_breached,
        iff(tia.tag_extended_breach_at is not null, true, false) as is_extendedly_breached,
        iff(tia.tag_l2_confirmed_at is not null, true, false) as is_l2_handoff_confirmed,
        iff(ame.count_agent_work_time_breach > 0, true, false) as is_resolution_sla_breached,
        iff(ame.count_first_reply_time_breach > 0, true, false) as is_first_reply_sla_breached,
        iff(ame.count_next_reply_time_breach > 0, true, false) as is_next_reply_sla_breached,
        ame.agent_work_time_breached_at,
        ame.first_reply_time_breached_at,
        ame.next_reply_time_breached_at,
        ame.agent_work_time_sla_name,
        ame.first_reply_time_sla_name,
        ame.next_reply_time_sla_name,
        case
            when tic.custom_root_cause_support
                    in ('eor__managing_existing_contract__eor_invoices__incorrect_amount',
                    'eor__managing_existing_contract__eor_invoices__incorrect_deposit_amount',
                    'eor__managing_existing_contract__eor_invoices__invoice_detail_request',
                    'eor__managing_existing_contract__eor_invoices__missing_items_from_invoice')
            then 'Invoice'
            when tic.custom_root_cause_support ilike 'eor__managing_existing_contract__health_benefits__payout' then 'Healthcare'
            when tic.custom_root_cause_support
                    in ('eor__managing_existing_contract__payroll_taxes__employee_tax_document__year_end_tax_documents',
                    'eor__managing_existing_contract__payroll_taxes__employee_tax_document__tax_declarations',
                    'eor__managing_existing_contract__payroll_taxes__general_country_taxation_question',
                    'eor__managing_existing_contract__payroll_taxes__tax_breakdown')
            then 'Tax'
            when tic.custom_root_cause_support
                    in ('eor__managing_existing_contract__payroll__incorrect_payouts__incorrect_net_salary',
                    'eor__managing_existing_contract__payroll__incorrect_payouts__incorrect_gross_salary',
                    'eor__managing_existing_contract__payroll__incorrect_payouts__incorrect_prorata_salary',
                    'eor__managing_existing_contract__terminations__final_payout__incorrect_prorata_salary_calculation')
            then 'QA and Automation'
            when tic.custom_root_cause_support
                     in ('eor__managing_existing_contract__payroll__incorrect_payouts__incorrectly_taxed_adjustments',
                         'eor__managing_existing_contract__payroll__missing_items_in_payroll__missing_allowance',
                         'eor__managing_existing_contract__payroll__missing_items_in_payroll__missing_bonus',
                        'eor__managing_existing_contract__payroll__missing_items_in_payroll__missing_expense')
            then 'Adjustment'
            when tic.custom_root_cause_support
                    in ('eor__managing_existing_contract__payroll__missing_items_in_payroll__missing_salary_payment',
                    'eor__managing_existing_contract__payroll__incorrect_payouts__incorrect_taxation')
            then 'Payroll Processing'
            when tic.custom_root_cause_support
                    in ('eor__managing_existing_contract__terminations__final_payout__missing_13th/14th_salary',
                    'eor__managing_existing_contract__payroll__missing_items_in_payroll__missing_13th/14th_salary')
            then '13th/14th paycheck'
            when tic.custom_root_cause_support = 'eor__managing_existing_contract__payroll__one-off_payment_request' then 'Off cycle payroll'
            when tic.custom_root_cause_support = 'eor__managing_existing_contract__payroll__overtime_payment_request' then 'Overtime'
            when tic.custom_root_cause_support = 'eor__managing_existing_contract__payslip__incorrect_employee_details' then 'Employee Details'
            when tic.custom_root_cause_support
                    in ('eor__managing_existing_contract__payslip__payslip_availability/missing_payslip',
                    'eor__managing_existing_contract__payslip__unknown/dipsuted_deductions') then 'Payslips'
            when tic.custom_root_cause_support = 'eor__managing_existing_contract__pension__contribution_changes' then 'Pension'
            when tic.custom_root_cause_support = 'eor__managing_existing_contract__terminations__deposit_refund' then 'Deposit'
            when tic.custom_root_cause_support
                    in ('eor__managing_existing_contract__terminations__final_payout__severance_payout',
                    'eor__managing_existing_contract__terminations__final_payout__vacation_accrual_payout')
            then 'Offboarding Payments'
            when tic.custom_root_cause_support = 'eor__managing_existing_contract__time-off__time-off_payment_calculation' then 'Time Off'
            when tic.custom_root_cause_support = 'eor__setup_stage__quote__deposit_-_common_questions/issues' then 'Quotes'
            when tic.custom_root_cause_support ilike 'gp__%' then 'Global Payroll'
        end as core_ops_program,
        iff(tic.created_at between eodi.created_at and coalesce(eodi.deel_countersigned_ea_timestamp, eodi.updated_at), true, false) as is_submitted_during_employee_onboarding

    from {{ source('zendesk_support', 'ticket') }} as tic
        left join {{ ref('zd_users') }} as ur
            on tic.submitter_id = ur.id
        left join deel_decision_on_root_cause as dar
            on dar.ticket_id = tic.id
        left join norah_spam_tagged_or_csm as tg
            on tic.id = tg.ticket_id
        left join root_cause_input as rci
            on rci.ticket_id = tic.id
        left join first_ever_group as feg
            on feg.ticket_id = tic.id
        left join raw.zendesk_support."GROUP" as g
            on feg.first_group_id = g.id
        left join second_ever_group as seg
            on seg.ticket_id = tic.id
        left join raw.zendesk_support."GROUP" as sg
            on seg.second_group_id = sg.id
        left join last_comment as lc
            on lc.ticket_id = tic.id
        left join ticket_form as tf
            on tf.form_id = tic.ticket_form_id
        left join {{ ref('simplesat_cx') }} as ss
            on ss.external_id = tic.id
        left join {{ ref('simplesat_hrx') }} as sshrx
            on sshrx.external_id = tic.id
        left join {{ ref('zd_users') }} as ur2
            on tic.custom_agent_owning_csat_id = ur2.id
        left join {{ ref('zd_users') }} as ur3
            on ss.ticket_team_member_email = ur3.email
        left join {{ ref('zd_users') }} as ur4
            on tic.custom_escalator_id = ur4.id
        left join {{ ref('zd_tickets_abandoned_chats') }} as ab
            on ab.ticket_id = tic.id
        left join zd_profile_type as pt
            on pt.ticket_id = tic.id
        left join admin_tag as atg
            on atg.ticket_id = tic.id
        left join sf_tier as sft
            on sft.ticket_id = tic.id
        left join sf_team_size as sfz
            on sfz.ticket_id = tic.id
        left join zd_jira_incorrectly_escalated as zdes
            on zdes.ticket_id = tic.id
        left join zd_with_jira_done as zdji
            on zdji.ticket_id = tic.id
        left join first_escalated_at as fet
            on fet.ticket_id = tic.id
        left join tags
            on tags.ticket_id = tic.id
        left join tags_inserted_at as tia
            on tia.ticket_id = tic.id
        left join {{ ref('zd_tickets_status_duration') }} as tsd
            on tsd.ticket_id = tic.id
        left join zd_jira_team_owner as jto
            on jto.ticket_id = tic.id
        left join zd_all_metrics_events as ame
            on ame.ticket_id = tic.id
        left join eor_onboarding_dimensions as eodi --Join for employee onboarding dashboard - inbound email
            on eodi.invited_employee_email = ur.email and inbound_or_outbound = 'inbound'
)

select
    t.id,
    t.allow_channelback,
    t.assignee_id,
    t.brand_id,
    t.created_at,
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
    t.submitter_name,
    t.submitter_role,
    t.is_submitter_agent,
    t.submitter_email,
    t.internal_help_requester_team_lead,
    t.internal_help_requester_pod,
    t.internal_help_requester_cohort,
    t.internal_help_requester_cohort_starting_flag,
    t.internal_help_requester_cohort_flag,
    t.ticket_form_id,
    t.form_name,
    t.type,
    t.url,
    t.via_channel,
    t.via_source_from_id,
    t.via_source_from_title,
    t.via_source_rel,
    t.custom_root_cause_employee_experience_,
    coalesce(t.custom_root_cause_support, ti.custom_root_cause_support) as custom_root_cause_support,
    t.custom_role,
    t.custom_jira_active_,
    t.custom_issue_type,
    t.custom_manual_kyc_root_cause,
    t.custom_country,
    t.custom_new_kyc_request_root_cause,
    t.custom_sunshine_user_id,
    t.custom_sunshine_conversation_id,
    t.custom_employee_country,
    t.custom_support_internal_help_request_type,
    t.opening_team_identity,
    t.custom_what_is_your_request_or_inquiry_related_to_,
    t.custom_why_did_the_user_reach_out,
    t.custom_ex_escalated_ticket,
    t.custom_ticket_escalated_from,
    ti3.created_at as ticket_escalated_from_created_at,
    ti3.priority as ticket_escalated_from_priority,
    t.custom_fin_crime_escalated_ticket,
    t.custom_payroll_escalated_ticket,
    t.custom_legal_escalated_ticket,
    t.custom_mobility_escalated_ticket,
    t.custom_global_payroll_escalated_ticket,
    t.escalated_side_ticket,
    ti2.status as escalated_side_ticket_status,
    ti2.priority as escalated_side_ticket_priority,
    zdu.name as escalated_ticket_assignee,
    t.custom_escalator_id,
    t.custom_side_ticket_id,
    t.custom_domain,
    t.escalator_name,
    t.escalator_team_lead,
    t.escalator_pod,
    t.escalator_age,
    t.escalator_cohort,
    t.escalator_cohort_starting_flag,
    t.escalator_cohort_flag,

    t.deel_advance_decision,
    t.poa_decision,
    t.eor_quote_decision,
    t.is_deel_advance_approved,
    t.is_poa_approved,
    t.is_eor_quote_approved,
    t.product_area,

    ---Simplesat CX & ZD integration
    t.custom_agent_owning_csat,
    t.csat_agent_team_lead,
    t.csat_agent_pod,
    t.csat_agent_age,
    t.csat_agent_cohort,
    t.csat_cohort_starting_flag,
    t.csat_agent_cohort_flag,
    t.custom_csat_reason,
    t.custom_agent_resolution,
    t.custom_other_feedback,
    t.custom_agent_csat_followup,
    t.custom_agent_csat_score,
    t.custom_deel_cs_csat_score,
    t.custom_agent_empathy_score,

    ---Simplesat HRX & ZD integration
    t.hrx_csat_score,
    t.hrx_csat_follow_up_answer,
    t.hrx_csat_agent_name,
    t.hrx_csat_agent_email,

    --Tickets tagging for different flows
    t.is_norah,
    t.is_norah_spam,
    t.is_csm_email,
    t.is_slack_norah,
    t.is_cx_escalated,
    t.is_cx_escalated_to_fincrime,
    t.is_cx_escalated_to_ex,
    t.is_cx_escalated_to_sales,
    t.is_cx_escalated_to_csm,
    t.is_cx_escalated_to_payroll,
    t.is_cx_escalated_to_jira,
    t.is_cx_escalated_l1_to_l2,
    t.is_isaac,
    t.is_layla,
    t.is_long_hold_exit,
    t.is_reopened_by_jira_update,
    t.tag_poa,
    t.tag_advance,
    t.tag_eor_quote,
    t.tag_eor_amendment,
    t.tag_eor_quote_and_amendment,
    t.tags_to_exclude_for_cx,
    t.tags_non_responsive,
    t.tags_escalated_from_support,
    t.tags_deescalate_to_support,
    t.tags_tier_1,
    t.tags_tier_2,
    t.tags_strategic,
    t.tags_admin_vip,
    t.tags_admin_reduced_trust,
    t.tags_client_profiletype,
    t.tags_employee_profiletype,
    t.tags_contractor_profiletype,
    t.pod_priority_case,
    t.was_incorrectly_escalated,
    t.zd_on_hold_with_jira_escalated_already_closed,
    t.advance_amount,
    t.quote_contract_id,
    t.first_group_ever,
    t.second_group_ever,
    t.enduser_abandoned_after_5m_frt,
    t.created_date_category,
    t.last_chat_load_root_cause,
    t.root_cause_team,
    t.last_root_cause_date,
    t.last_agent_comment_created_at,
    t.last_requestor_comment_created_at,
    t.last_employee_experience_comment_created_at,
    t.last_payroll_comment_created_at,
    t.last_customer_support_comment_created_at,
    t.request_type,
    t.inbound_or_outbound,
    t.zd_profile_type,
    t.admin_tag,
    t.sf_tier,
    t.sf_team_size,
    t.first_escalated_at,
    t.internal_request_original_ticket_id,
    t.tags,
    t.max_escalated_at,
    t.claimed_at,
    t.jira_escalated_at,
    t.jira_escalated_team_owner,
    t.last_handoff_at,   --- For SOP L2 only
    t.handoff_destination,
    ti3.handoff_destination as escalated_ticket_handoffed_to,
    t.is_delayed_handoff,
    t.hold_status_duration_hours,
    t.tag_handoff_breach_at,
    t.tag_internal_breach_at,
    t.tag_external_breach_at,
    t.tag_extended_breach_at,
    t.is_handoff_breached,
    t.is_internally_breached,
    t.is_externally_breached,
    t.is_extendedly_breached,
    t.is_l2_handoff_confirmed,
    t.is_resolution_sla_breached,
    t.is_first_reply_sla_breached,
    t.is_next_reply_sla_breached,
    t.agent_work_time_breached_at,
    t.first_reply_time_breached_at,
    t.next_reply_time_breached_at,
    t.agent_work_time_sla_name,
    t.first_reply_time_sla_name,
    t.next_reply_time_sla_name,
    t.core_ops_program,
    t.is_submitted_during_employee_onboarding,
    case
        when t.form_name = 'Support Internal requests' and ti.was_incorrectly_escalated = true
        then true
    end as original_ticket_was_incorrectly_escalated

from base as t
left join base as ti
    on t.internal_request_original_ticket_id = ti.id
left join base as ti2
    on t.escalated_side_ticket = ti2.id
left join {{ ref('zd_users') }} as zdu
    on ti2.assignee_id = zdu.id
left join base as ti3
    on t.custom_ticket_escalated_from = ti3.id


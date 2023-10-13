-- fact_jira_issues.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['jira'],
    persist_docs={"relation": true, "columns": true}
) }}

with int_jira_issues as (
    select *
    from {{ ref('int_jira_deel__issues') }}
),

oshd_epics_child_info as (
    select
        ji.issue_id,
        ji.epic_issue_id,
        ji.created_at,
        coalesce(ji.resolved_at, current_timestamp) as resolved_date_or_now,
        parent.ops_service_help_desk_subgroup as parent_service_help_desk_subgroup,
        lag(resolved_date_or_now) over (partition by ji.epic_issue_id order by ji.created_at asc) as previous_escalation_resolved_at

    from
        int_jira_issues as ji
        left join int_jira_issues as parent
            on parent.issue_id = ji.epic_issue_id
    where
        ji.epic_issue_id is not null
        and ji.project_key in ('OSHD', 'COHD')
),

aggregated_oshd_epics_child_escalations as (
    select
        epic_issue_id,
        count(distinct issue_id) as number_of_escalated_tickets,
        sum(case
                when created_at >= previous_escalation_resolved_at or previous_escalation_resolved_at is null
                    then datediff(min, created_at, resolved_date_or_now)
                when created_at < previous_escalation_resolved_at and resolved_date_or_now < previous_escalation_resolved_at
                    then 0
                when created_at < previous_escalation_resolved_at and resolved_date_or_now >= previous_escalation_resolved_at
                    then datediff(min, previous_escalation_resolved_at, resolved_date_or_now)
            end) as duration_min_of_escalated_tickets
    from oshd_epics_child_info
    group by 1
),

aggregated_child_epics_info as (
    select
        epic_key,
        listagg(distinct assignee_name, ', ') within group (order by assignee_name) as assignees
    from
        int_jira_issues
    where issue_type != 'Epic'
    group by 1
),

slas as (
    select
        sla.issue_id,
        sla.sla_name,
        sla.is_sla_breached
    from
        {{ ref('int_jira_deel__slas') }} as sla
),

core_ops_slas as (
    select
        issue_id,
        boolor_agg(case
                       when sla_name in ('Core Operations - First Response Time',
                                         'Time to response - Ticket re-opened - SLA restarted') then is_sla_breached
                   end) as is_coreops_sla_response_breached,
        boolor_agg(case
                       when sla_name in ('Core Operations - Total Resolution Time',
                                         'Time to Resolution - Ticket re-opened - SLA restarted',
                                         'Core Operations - Operating Resolution Time') then is_sla_breached
                   end) as is_coreops_sla_resolution_breached,
        boolor_agg(case
                       when sla_name in ('Core Operations - First Response Time',
                                         'Time to response - Ticket re-opened - SLA restarted',
                                         'Core Operations - Total Resolution Time',
                                         'Time to Resolution - Ticket re-opened - SLA restarted',
                                         'Core Operations - Operating Resolution Time') then is_sla_breached
                   end) as is_any_coreops_sla_breached
    from
        slas
    group by 1
),

zd_escalated_domain as (
    select
       jl.jira_issue_id,
       t.root_cause_domain_mapping as zd_escalated_ticket_domain
    from
        {{ ref('int_zendesk_support_deel__jira_links') }} as jl
        left join {{ ref('int_zendesk_support_deel__root_cause_mapping') }} as t
            on jl.ticket_id = t.ticket_id
    where t.root_cause_domain_mapping is not null
    qualify row_number() over(partition by jl.jira_issue_id order by jl.jira_link_created_at asc) = 1
),

final as (
    select

        -- IDs
        ji.issue_id,
        ji.epic_issue_id,
        ji.top_epic_issue_id,
        ji.deel_user_profile_id,
        ji.contract_oid,
        ji.ea_redlining_organization_id,
        ji.ea_redlining_contract_oid,
        ji.gm_contract_id,
        ji.opsf_simplesat_id,


        -- Strings
        ji.issue_key,
        ji.issue_summary,
        ji.issue_description,
        ji.resolution,
        ji.project_key,
        ji.project_name,
        ji.project_category,
        ji.assignee_name,
        ji.assignee_email,
        ji.reporter_name,
        ji.reporter_email,
        ji.reporter_groups,
        ji.form_name,
        ji.lead_name,
        ji.user_group_dev,
        ji.priority,
        ji.priority_order,
        ji.status_category,
        ji.status_name,
        case
            when ji.project_key = 'OSHD' and ji.issue_type = 'Subtask' and ji.escalated_to is not null then 'Escalated from ' || eci.parent_service_help_desk_subgroup
            else ji.issue_type
        end as issue_type,
        ji.created_date_category,
        ji.bug_discovered_on,
        ji.epic_name,
        ji.epic_key,
        ji.top_epic_name,
        ji.top_epic_key,
        ji.has_code_changes,
        ji.issue_category,
        ji.team_handling,
        ji.oshd_team_handling,
        ji.target_kpi,
        ji.ticket_size,
        ji.impact_field,
        ji.product_bug_type,
        ji.production_bug,
        ji.client_name_requester,
        ji.legal_request_type,
        ji.incorrectly_requested,
        ji.corresponding_type_of_this_request,
        ji.decline_reason,
        ji.assigned_region_legal,
        ji.contractor_email,
        ji.sla_starting_timer_category,
        ji.team_owning_the_request,
        ji.oshd_tier,
        ji.product_team_owning_oshd_issue,
        ji.oshd_cause,
        ji.oshd_notes,
        ji.oshd_issue_sub_category,
        ji.oshd_subcategory,
        ji.oshd_subcategory_2,
        ji.oshd_gap_type,
        ji.oshd_is_bug,
        ji.first_status_update,
        ji.first_status_updated_by_user,
        ji.last_status_updated_by_user,
        ji.employment_country,
        ji.oshd_country,
        ji.customer_size,
        ji.ec_team,
        ji.high_value,
        ji.admin_link_to_the_profile,
        ji.oshd_request_type2,
        ji.withdrawal_provider,
        ji.withdrawal_currency,
        ji.eor_main_category,
        ji.what_is_lacking_escalation_reason,
        ji.what_is_lacking_author_name,
        ji.what_type_of_access_is_required,
        ji.what_type_of_access_is_required_author_name,
        ji.reasons_for_handover,
        ji.reasons_for_handover_author_name,
        ji.contractor_name,
        ji.product_line_assignment,
        ji.payroll_month,
        ji.was_this_false_alarm,
        ji.zd_escalator,
        ji.zd_escalator_team,
        ji.zd_escalator_pod,
        ji.release_status,
        ji.release_pm,
        ji.product_ops,
        ji.release_tier,
        ji.gtm_item,
        ji.financial_implications,
        ji.caused_by_issue_financial_implications,
        ji.gtm_product_vertical,
        ji.gtm_product_sla_compliance,
        ji.gtm_product_governance_compliance,
        ji.gtm_product_governance_epic_delays,
        ji.gtm_product_governance_closed_tickets,
        ji.gtm_stakeholder_governance_closed_tickets,
        ji.gtm_successful_compliance,
        ji.gtm_stakeholder_ticket_type,
        ji.gtm_stakeholder_governance_team_level_compliance,
        ji.gtm_product_team,
        ji.gtm_release_type,
        ji.gtm_rollout_plan,
        ji.gtm_product_director,
        ji.gtm_product_ops_manager,
        ji.gtm_success_metric,
        ji.gtm_looker_metric,
        ji.gtm_success_status,
        ji.gtm_who_is_impacted,
        ji.gtm_who_is_impacted_additional_details,
        ji.gtm_who_is_not_impacted,
        ji.gtm_rollout_plan_details,
        ji.gtm_confirm_if_any_implications_associated,
        ji.all_countries,
        ji.payroll_product_area,
        ji.global_payroll_area,
        ji.main_category_global_payroll,
        ji.ea_redlines,
        ji.redlining_type,
        ji.admin_contract_link,
        coalesce(ji.issue_domain, zdd.zd_escalated_ticket_domain) as issue_domain,
        ji.customer_tier,
        ji.components_health,
        ji.des_figma_status,
        ji.des_deel_ui_status,
        ji.des_documentation_status,
        ji.gm_country,
        ji.gm_internal_visa,
        ji.gm_request_type,
        ji.gm_request_subtype,
        ji.escalation_onhold_on_other_team,
        ji.rr_department,
        ji.rr_what_kind_of_op_risk,
        ji.rr_kind_of_third_party_risk,
        ji.rr_kind_of_tech_risk,
        ji.rr_kind_of_data_risk,
        ji.rr_kind_of_regulotaroy_risk,
        ji.rr_kind_of_data_breach,
        ji.rr_description_of_impact,
        ji.rr_impact_type,
        ji.rr_risk_severity,
        ji.rr_risk_probability,
        ji.rr_actions_taken_to_remedy,
        ji.rr_describe_actions_taken,
        ji.rr_describe_planned_actions,
        ji.rr_final_risk_event_score,
        ji.rr_risk_manager_name,
        ji.rr_risk_owner_name,
        ji.rr_mass_terminations,
        ji.rr_risk_type,
        ji.rr_product_area,
        ji.rr_team,
        ji.rr_slack_channel,
        ji.onhold_on_other_team,
        ji.manual_redlines_ea_change_required,
        ji.off_platform_redlining_level,
        ji.l2_and_l3_main_or_sub_category,
        ji.sop_team,
        ji.sop_escalate_to,
        ji.cxaa_request_type,
        ji.cxaa_root_cause,
        ji.cxaa_root_cause_comment,
        ji.pf_client,
        ji.pf_client_admin_link,
        ji.pf_client_tier,
        ji.pf_client_arr,
        ji.pf_churn_risk_score,
        ji.pf_churn_risk_justification,
        ji.pf_description,
        ji.pf_desired_solution,
        ji.pf_csm_priority_score,
        ji.pf_csm_priority_justification,
        ji.pf_product_vertical,
        ji.pf_business_unit,
        ji.pf_feature_location,
        ji.pf_possible_disadvantages,
        ji.pf_jira_zd_link,
        ji.pf_growth_opp,
        ji.pf_product_category,
        ji.pf_reporter_team,
        ji.pf_product_team,
        ji.opsf_business_unit,
        ji.opsf_churn_risk_score,
        ji.opsf_type_of_issue,
        ji.opsf_issue_manager,
        ji.opsf_issue_owner,
        ji.opsf_program,
        ji.opsf_nps_issue_type,
        ji.opsf_nps_status,
        ji.opsf_nps_user_comment,
        ji.opsf_client_name,
        ji.psd_payroll_root_cause,
        ji.psd_initial_ticket_quality,
        ji.psd_quality_label_reason,
        ji.is_this_for_eor_or_gp,
        ji.fincrime_type_of_review_requested,
        ji.fincrime_type_of_fraud_incident,
        ji.fincrime_accounts_count,
        ji.opsf_client_segment,
        ji.opsf_issue_category,
        ji.opsf_admin_org_link,
        ji.opsf_account_owner_manager,
        ji.opsf_vitally_note_link,
        ji.opsf_escalation_outcome,
        ji.opsf_employee_full_name,
        ji.global_mobility_bug_type,
        ji.global_mobility_work_type,
        ji.global_mobility_quarter,
        orga.department as assignee_department,
        orga.manager_deel_work_email as assignee_direct_manager_email,
        orga.manager_name as assignee_direct_manager_name,
        orgr.department as reporter_department,
        orgr.manager_deel_work_email as reporter_direct_manager_email,
        orgr.manager_name as reporter_direct_manager_name,
        cea.assignees,
        case
            when ji.project_key in ('OSHD', 'COHD') and ji.issue_type = 'Subtask' and ji.escalated_to in ('Employee Experience', 'HR Experience') then 'Employee Experience Service Desk'
            when ji.project_key in ('OSHD', 'COHD') and ji.issue_type = 'Subtask' and ji.escalated_to = 'Engineering' then 'TechOps - Product Bug Reporting & Technical Operations Request'
            when ji.project_key in ('OSHD', 'COHD') and ji.issue_type = 'Subtask' and ji.escalated_to = 'Core Operations' then 'Core Operations Service Desk'
            when ji.project_key in ('OSHD', 'COHD') and ji.issue_type = 'Subtask' and ji.escalated_to = 'Legal' then 'Legal Service Desk'
            when ji.project_key in ('OSHD', 'COHD') and ji.issue_type = 'Subtask' and ji.escalated_to = 'Customer Success' then 'Customer Success Service Desk'
            when ji.project_key in ('OSHD', 'COHD') and ji.issue_type = 'Subtask' and ji.escalated_to = 'Fintech Operations' then 'Fintech Service Desk'
            when ji.project_key in ('OSHD', 'COHD') and ji.issue_type = 'Subtask' and ji.escalated_to = 'Expansion Operations' then 'Expansion Operations Service Desk'
            when ji.project_key in ('OSHD', 'COHD') and ji.issue_type = 'Subtask' and ji.escalated_to = 'Immigration and Mobility' then 'Immigration and Mobility Service Desk'
            else ji.ops_service_help_desk_subgroup
        end as ops_service_help_desk_subgroup,
        case
            when ji.project_key = 'OSHD' and ji.issue_type = 'Subtask' and ji.escalated_to is not null then 'escalated'
            when ji.project_key = 'OSHD' and ji.issue_type != 'Subtask' then 'main'
        end as oshd_main_or_escalated,
        otm.fintech_and_connectivity_team,
        otm.fintech_and_connectivity_oshd_tier,

        otm.documents_oshd_tier,
        otm.verification_oshd_tier,

        otm.payin_oshd_tier,
        otm.payin_oshd_tier_3,

        otm.payouts_contractors_oshd_tier,
        otm.payouts_eor_gp_payouts_oshd_tier,
        -- TODO: Add these in a later PR
        --otm.payouts_contractors_oshd_tier_3,
        --otm.payouts_eor_gp_payouts_oshd_tier_3,
        otm.payout_oshd_tier_3,

        otm.deel_card_oshd_tier,
        otm.deel_card_oshd_tier_3,
        otm.deel_advance_oshd_tier,
        otm.deel_advance_oshd_tier_3,
        otm.deel_undefined_card_and_advance_oshd_tier_3,

        otm.onboarding_oshd_tier,
        otm.platform_oshd_tier,
        otm.contracts_core_oshd_tier,
        otm.extra_oshd_tier,
        otm.shield_oshd_tier,
        otm.integrations_oshd_tier,
        otm.api_oshd_tier,
        otm.eor_oshd_tier,

        -- Numerics
        ji.story_points,
        ji.times_reopened,
        ji.hours_to_resolution,
        ji.days_open,
        ji.number_of_assignees,
        ji.number_of_comments,
        ji.payroll_year,
        ji.amount_to_be_refunded,
        ji.zd_escalator_age,
        ji.ct_child_issues,
        ji.ct_closed_child_issues,
        ji.rr_usd_amount_financial_impact,
        ji.rr_number_of_users_affected,
        ji.rr_number_of_due_date_extensions,
        ji.count_linked_hoesd_issues,
        ji.opsf_nps_score,
        ji.opsf_arr,
        ji.opsf_org_id,
        case
            when ji.project_key = 'OSHD' and ji.issue_type != 'Subtask' then ece.number_of_escalated_tickets
        end as oshd_number_of_escalated_tickets,
        case
            when ji.project_key = 'OSHD' and ji.issue_type != 'Subtask' then ece.duration_min_of_escalated_tickets
        end as oshd_duration_min_of_escalated_tickets,

        -- Booleans
        ji.was_escalated,
        ji.is_reporter_employee_experience,
        ji.is_customer_request,
        ji.does_the_fix_require_deployment,
        ji.is_l3_escalated,
        ji.sla_target_end,
        ji.rr_data_breach_has_occured,
        ji.was_ever_onhold_on_3rd_party,
        ji.was_ever_on_3rd_party_enquiry_status,
        ji.label_was_escalated_to_engineering,
        ji.label_was_escalated_to_fintechops,
        ji.label_was_escalated_to_techops,
        ji.label_was_declined,
        ji.label_was_reopened,
        ji.has_linked_hoesd_issues,
        ji.is_oshd_request_related_to_zd_ticket,
        ji.is_oshd_related_to_gp_onboarding_hris,
        ji.oshd_select_type_of_ticket,
        core_ops_slas.is_coreops_sla_response_breached,
        core_ops_slas.is_coreops_sla_resolution_breached,
        core_ops_slas.is_any_coreops_sla_breached,

        -- Dates


        -- Timestamps
        ji.created_at,
        ji.resolved_at,
        ji.due_date,
        ji.ticket_start_date,
        ji.first_assigned_at,
        ji.sla_starting_timer,
        ji.first_response_time,
        ji.last_comment_date,
        ji.last_field_update_date,
        ji.first_status_update_at,
        ji.first_release_date,
        ji.current_release_date,
        ji.gm_visa_issuance_date,
        ji.gm_visa_expiration_date,
        ji.gm_pa_fee_invoice_issued_date,
        ji.gm_dep_fee_invoice_issued_date,
        ji.gm_doc_fee_invoice_issued_date,
        ji.gm_cancellation_fee_invoice_issued_date,
        ji.rr_due_date,
        ji.tpt_breached_at,
        ji.pending_requestor_breached_at,
        ji.l3_breached_at,
        ji.pf_due_date,
        ji.pf_timestamp,
        ji.was_escalated_at,
        ji.epic_child_earliest_start_date,
        ji.epic_child_latest_end_date,
        ji.first_sprint_added_time,

        -- Semi-structured data
        ji.stakeholders,
        ji.flag_if_any_of_the_following_apply_to_your_release,
        ji.release_type,
        ji.labels_array,
        ji.caused_by_issue_ids,
        ji.caused_by_issue_keys,
        ji.caused_by_issue_statuses,
        ji.gm_visa_type_array

    from int_jira_issues as ji
        left join {{ ref('int_jira_deel__oshd_tier_mapping') }} as otm
            on otm.issue_id = ji.issue_id
        left join {{ ref('int_deel_engage_deel_org_chart') }} as orga
            on orga.deel_work_email = ji.assignee_email
        left join {{ ref('int_deel_engage_deel_org_chart') }} as orgr
            on orgr.deel_work_email = ji.reporter_email
        left join zd_escalated_domain as zdd
            on zdd.jira_issue_id = ji.issue_id
        left join core_ops_slas
            on core_ops_slas.issue_id = ji.issue_id and ops_service_help_desk_subgroup = 'Core Operations Service Desk'
        left join oshd_epics_child_info as eci
            on eci.issue_id = ji.issue_id
        left join aggregated_oshd_epics_child_escalations as ece
            on ece.epic_issue_id = ji.issue_id
        left join aggregated_child_epics_info as cea
            on cea.epic_key = coalesce(ji.epic_key, ji.issue_key)
)

select *
from
    final

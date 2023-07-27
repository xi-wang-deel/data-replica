{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"]
) }}

with oshd_child_tickets as (
    select distinct
        ji.issue_id,
        ji.issue_key,
        ji.issue_type,
        ji.created_at,
        ji.epic_issue_id,
        parent.ops_service_help_desk_subgroup as parent_service_help_desk_subgroup,
        coalesce(ji.resolved_at, current_timestamp) as resolved_date_or_now,
        jcl.field_name,
        first_value(jcl.field_option_name) over(partition by jcl.issue_id order by jcl.field_updated_at desc) as escalated_to
    from
        {{ ref('int_jira_issues') }} ji
        left join {{ ref('int_jira_issues') }} parent on parent.issue_id = ji.epic_issue_id
        left join {{ ref('int_jira_changelogs') }} as jcl on ji.issue_id = jcl.issue_id and jcl.field_name = 'Escalated to' and jcl.field_option_name is not null
    where
        ji.epic_issue_id is not null
        and ji.project_key in ('OSHD', 'COHD')
),

oshd_child_tickets_2 as (
    select
        *,
        lag(resolved_date_or_now) over (partition by epic_issue_id order by created_at asc) as previous_escalation_resolved_at
    from oshd_child_tickets
    order by created_at asc
),

escalated_info as (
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
    from oshd_child_tickets_2
    group by 1
),

high_value_info as (
    select
        issue_id,
        field_option_name as high_value
    from {{ ref('int_jira_changelogs') }}
    where field_name = 'High Value'
    and field_option_name is not null
    qualify row_number() over(partition by issue_id order by field_updated_at desc) = 1
),

combined_epic_assigned as (
    select
        epic_key,
        listagg(distinct assignee_name, ', ') within group (order by assignee_name) as assignees
    from {{ ref('int_jira_issues') }}
    where issue_type != 'Epic'
    group by 1
),

label_search as (
    select
        lab.issue_id,
        case
            when array_contains('escalated-engineering'::variant, lab.labels_array) then true
        end as label_was_escalated_to_engineering,
        case
            when array_contains('escalated-fintech-ops'::variant, lab.labels_array) then true
        end as label_was_escalated_to_fintechops,
        case
            when array_contains('escalated-tech-ops'::variant, lab.labels_array) then true
        end as label_was_escalated_to_techops
    from {{ ref('int_jira_issues') }} as lab
    group by 1,2,3,4
),

slas as (
    select
        sla.issue_id,
        sla.sla_name,
        sla.is_sla_breached
    from
        {{ ref('fact_jira_slas') }} sla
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

zd_domain_for_escalations as (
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

linked_issues as (
    select
        issue_id,
        count(case when related_issue_project_key = 'HOESD' then 1 end) as count_linked_hoesd_issues,
        count_linked_hoesd_issues > 0 as has_linked_hoesd_issues
    from {{ ref('fact_jira_issue_links') }}
    group by 1
)

select
    ji.issue_id,
    ji.created_at,
    ji.issue_key,
    ji.issue_summary,
    ji.issue_description,
    ji.resolution,
    ji.resolved_at,
    ji.due_date,
    ji.project_key,
    ji.project_name,
    ji.project_category,
    ji.assignee_name,
    ji.assignee_email,
    ji.reporter_name,
    ji.reporter_groups,
    ji.form_name,
    ji.lead_name,
    ji.user_group_dev,
    ji.priority,
    ji.priority_order,
    ji.status_category,
    ji.labels_array,
    ji.status_name,
    case
        when ji.project_key = 'OSHD' and ji.issue_type = 'Subtask' and ct2.escalated_to is not null then 'Escalated from ' || ct2.parent_service_help_desk_subgroup
        else ji.issue_type
    end as issue_type,
    ji.created_date_category,
    ji.bug_discovered_on,
    ji.epic_name,
    ji.epic_issue_id,
    ji.epic_key,
    ji.top_epic_name,
    ji.top_epic_issue_id,
    ji.top_epic_key,
    ji.has_code_changes,
    ji.issue_category,
    ji.team_handling,
    ji.oshd_team_handling,
    ji.story_points,
    ji.was_escalated,
    ji.times_reopened,
    ji.ticket_start_date,
    ji.target_kpi,
    ji.ticket_size,
    ji.impact_field,
    ji.first_assigned_at,
    ji.hours_to_resolution,
    ji.product_bug_type,
    ji.production_bug,
    ji.client_name_requester,
    ji.legal_request_type,
    ji.incorrectly_requested,
    ji.corresponding_type_of_this_request,
    ji.decline_reason,
    ji.assigned_region_legal,
    ji.days_open,
    ji.contractor_email,
    ji.sla_starting_timer,
    ji.sla_starting_timer_category,
    ji.first_response_time,
    ji.team_owning_the_request,
    ji.number_of_assignees,
    ji.number_of_comments,
    case
        when ji.project_key in ('OSHD', 'COHD') and ji.issue_type = 'Subtask' and ct2.escalated_to in ('Employee Experience', 'HR Experience') then 'Employee Experience Service Desk'
        when ji.project_key in ('OSHD', 'COHD') and ji.issue_type = 'Subtask' and ct2.escalated_to = 'Engineering' then 'TechOps - Product Bug Reporting & Technical Operations Request'
        when ji.project_key in ('OSHD', 'COHD') and ji.issue_type = 'Subtask' and ct2.escalated_to = 'Core Operations' then 'Core Operations Service Desk'
        when ji.project_key in ('OSHD', 'COHD') and ji.issue_type = 'Subtask' and ct2.escalated_to = 'Legal' then 'Legal Service Desk'
        when ji.project_key in ('OSHD', 'COHD') and ji.issue_type = 'Subtask' and ct2.escalated_to = 'Customer Success' then 'Customer Success Service Desk'
        when ji.project_key in ('OSHD', 'COHD') and ji.issue_type = 'Subtask' and ct2.escalated_to = 'Fintech Operations' then 'Fintech Service Desk'
        when ji.project_key in ('OSHD', 'COHD') and ji.issue_type = 'Subtask' and ct2.escalated_to = 'Expansion Operations' then 'Expansion Operations Service Desk'
        when ji.project_key in ('OSHD', 'COHD') and ji.issue_type = 'Subtask' and ct2.escalated_to = 'Immigration and Mobility' then 'Immigration and Mobility Service Desk'
        else ji.ops_service_help_desk_subgroup
    end as ops_service_help_desk_subgroup,
    case
        when ji.project_key = 'OSHD' and ji.issue_type = 'Subtask' and ct2.escalated_to is not null then 'escalated'
        when ji.project_key = 'OSHD' and ji.issue_type != 'Subtask' then 'main'
    end as oshd_main_or_escalated,
    case
        when ji.project_key = 'OSHD' and ji.issue_type != 'Subtask' then ei.number_of_escalated_tickets
    end as oshd_number_of_escalated_tickets,
    case
        when ji.project_key = 'OSHD' and ji.issue_type != 'Subtask' then ei.duration_min_of_escalated_tickets
    end as oshd_duration_min_of_escalated_tickets,
    ji.last_comment_date,
    ji.last_field_update_date,
    ji.oshd_tier,
    ji.product_team_owning_oshd_issue,
    ji.oshd_cause,
    ji.oshd_notes,
    ji.oshd_issue_sub_category,
    ji.payments_oshd_tier,
    ji.payin_oshd_tier,
    ji.payin_oshd_tier_3,
    ji.payout_oshd_tier,
    ji.payout_oshd_tier_3,
    ji.deel_card_oshd_tier,
    ji.deel_card_oshd_tier_3,
    ji.deel_advance_oshd_tier,
    ji.deel_advance_oshd_tier_3,
    ji.deel_undefined_card_and_advance_oshd_tier_3,
    ji.onboarding_oshd_tier,
    ji.platform_oshd_tier,
    ji.contracts_core_oshd_tier,
    ji.extra_oshd_tier,
    ji.shield_oshd_tier,
    ji.integrations_oshd_tier,
    ji.api_oshd_tier,
    ji.eor_oshd_tier,
    ji.oshd_subcategory,
    ji.oshd_subcategory_2,
    ji.oshd_gap_type,
    ji.oshd_is_bug,
    ji.first_status_update_at,
    ji.first_status_update,
    ji.first_status_updated_by_user,
    ji.last_status_updated_by_user,
    ji.is_reporter_employee_experience,
    ji.employment_country,
    hvi.high_value,
    cea.assignees,
    ji.deel_user_profile_id,
    ji.admin_link_to_the_profile,
    ji.request_type_v2,
    ji.withdrawal_provider,
    ji.withdrawal_currency,
    ji.eor_main_category,
    ji.what_is_lacking_escalation_reason,
    ji.what_is_lacking_author_name,
    ji.what_type_of_access_is_required,
    ji.what_type_of_access_is_required_author_name,
    ji.reasons_for_handover,
    ji.reasons_for_handover_author_name,
    lab.label_was_escalated_to_engineering,
    lab.label_was_escalated_to_fintechops,
    lab.label_was_escalated_to_techops,
    ji.contractor_name,
    ji.amount_to_be_refunded,
    ji.product_line_assignment,
    ji.payroll_month,
    ji.payroll_year,
    ji.was_this_false_alarm,
    ji.zd_escalator,
    ji.zd_escalator_team,
    ji.zd_escalator_pod,
    ji.zd_escalator_age,
    ji.release_date,
    ji.release_status,
    ji.release_pm,
    ji.product_ops,
    ji.release_tier,
    ji.release_product_area,
    ji.release_type,
    ji.gtm_item,
    ji.financial_implications,
    ji.caused_by_issue_financial_implications,
    ji.stakeholders,
    ji.caused_by_issue_ids,
    ji.caused_by_issue_keys,
    ji.caused_by_issue_statuses,
    ji.ct_child_issues,
    ji.ct_closed_child_issues,
    ji.all_countries,
    ji.is_customer_request,
    ji.payroll_product_area,
    ji.global_payroll_area,
    ji.main_category_global_payroll,
    ji.does_the_fix_require_deployment,
    ji.ea_redlines,
    ji.redlining_type,
    ji.admin_contract_link,
    ji.contract_oid,
    ji.ea_redlining_organization_id,
    ji.ea_redlining_contract_oid,
    coalesce(ji.issue_domain, zdd.zd_escalated_ticket_domain) as issue_domain,
    ji.is_l3_escalated,
    ji.customer_tier,
    ji.components_health,
    ji.des_figma_status,
    ji.des_deel_ui_status,
    ji.des_documentation_status,
    ji.sla_target_end,
    ji.gm_contract_id,
    ji.gm_country,
    ji.gm_visa_type_array,
    ji.gm_internal_visa,
    ji.gm_visa_issuance_date,
    ji.gm_visa_expiration_date,
    ji.gm_pa_fee_invoice_issued_date,
    ji.gm_dep_fee_invoice_issued_date,
    ji.gm_doc_fee_invoice_issued_date,
    ji.gm_cancellation_fee_invoice_issued_date,
    ji.escalation_onhold_on_other_team,
    ji.rr_department,
    ji.rr_what_kind_of_op_risk,
    ji.rr_data_breach_has_occured,
    ji.rr_kind_of_third_party_risk,
    ji.rr_kind_of_tech_risk,
    ji.rr_kind_of_data_risk,
    ji.rr_kind_of_regulotaroy_risk,
    ji.rr_kind_of_data_breach,
    ji.rr_description_of_impact,
    ji.rr_usd_amount_financial_impact,
    ji.rr_number_of_users_affected,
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
    ji.rr_due_date,
    ji.onhold_on_other_team,
    ji.was_ever_onhold_on_3rd_party,
    ji.was_ever_on_3rd_party_enquiry_status,
    ji.manual_redlines_ea_change_required,
    ji.off_platform_redlining_level,
    ji.l2_and_l3_main_or_sub_category,
    ji.sop_team,
    ji.sop_escalate_to,
    ji.cxaa_request_type,
    ji.cxaa_root_cause,
    ji.cxaa_root_cause_comment,
    ji.tpt_breached_at,
    ji.pending_requestor_breached_at,
    ji.l3_breached_at,
    ji.pf_client,
    ji.pf_client_admin_link,
    ji.pf_client_tier,
    ji.pf_client_arr,
    ji.pf_churn_risk_score,
    ji.pf_churn_risk_justification,
    ji.pf_description,
    ji.pf_desired_solution,
    ji.pf_csm_piority_score,
    ji.pf_csm_piority_justification,
    ji.pf_product_vertical,
    ji.pf_business_unit,
    ji.pf_feature_location,
    ji.pf_possible_disadvantages,
    ji.pf_jira_zd_link,
    ji.pf_growth_opp,
    ji.pf_due_date,
    ji.pf_timestamp,
    ji.pf_product_category,
    ji.pf_reporter_team,
    ji.opsf_business_unit,
    ji.opsf_churn_risk_score,
    ji.opsf_type_of_issue,
    ji.opsf_issue_manager,
    ji.opsf_issue_owner,
    ji.opsf_program,
    ji.opsf_simplesat_id,
    ji.opsf_nps_issue_type,
    ji.opsf_nps_score,
    ji.opsf_nps_status,
    ji.opsf_nps_user_comment,
    ji.psd_payroll_root_cause,
    ji.psd_initial_ticket_quality,
    ji.psd_quality_label_reason,
    core_ops_slas.is_coreops_sla_response_breached,
    core_ops_slas.is_coreops_sla_resolution_breached,
    core_ops_slas.is_any_coreops_sla_breached,
    li.count_linked_hoesd_issues,
    li.has_linked_hoesd_issues,
    ji.is_this_for_eor_or_gp,
    ji.fincrime_type_of_review_requested,
    ji.fincrime_type_of_fraud_incident

from {{ ref('int_jira_issues') }} ji
    left join escalated_info ei
        on ei.epic_issue_id = ji.issue_id
    left join oshd_child_tickets_2 ct2
        on ct2.issue_id = ji.issue_id
    left join high_value_info hvi
        on hvi.issue_id = coalesce(ji.epic_issue_id, ji.issue_id)
    left join combined_epic_assigned cea
        on cea.epic_key = coalesce(ji.epic_key, ji.issue_key)
    left join label_search as lab
        on lab.issue_id = ji.issue_id
    left join core_ops_slas
        on core_ops_slas.issue_id = ji.issue_id and ops_service_help_desk_subgroup = 'Core Operations Service Desk'
    left join zd_domain_for_escalations as zdd
        on zdd.jira_issue_id = ji.issue_id
    left join linked_issues as li
        on li.issue_id = ji.issue_id

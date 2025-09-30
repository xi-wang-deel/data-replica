-- fact_jira_issues.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['jira']
) }}

with int_jira_issues as (
    select *
    from {{ ref('int_jira_deel__issues') }}
),

jira_user as (
    select *
    from {{ ref('stg_jira_deel__user') }}
),

deel_org_chart as (
    select *
    from {{ ref('int_deel_hr_deel_org_chart') }}
),

int_jira_slas as (
    select
        issue_id,
        sla_name,
        is_sla_breached,
        sla_stop_time
    from {{ ref('int_jira_deel__slas') }}
),

int_jira_zendesk_links as (
    select *
    from {{ ref('int_zendesk_support_deel__jira_links') }}
),

zendesk_tickets as (
    select
        ticket_id,
        zd_rc_0_domain
    from {{ ref('int_zendesk_support_deel__tickets') }}
),

int_contracts as (
    select
        contract_oid,
        client_legal_entity_id,
        organization_id
    from {{ ref('int_contracts') }}
    group by all
),

dim_gp_entities as (
    select
        payroll_legal_entity_id,
        legal_entity_name,
        has_embedded_payroll_enabled
    from {{ ref('dim_gp_entities') }}
),

country_assignments as (
    select
        iff(country_name = 'Bolivia, Plurinational State of', 'Bolivia', country_name) as country_name,
        count(distinct case when assigned_role = 'PRM' then assigned_email end) as total_prms_per_country,
        listagg(distinct case when assigned_role = 'Payroll Regional Lead' then assigned_email end, ', ') as assigned_regional_leads_list,
        listagg(distinct case when assigned_role = 'Payroll Team Lead' then assigned_email end, ', ') as assigned_team_leads_list
    from {{ ref('dim_country_assignments') }}
    where
        assigned_role in ('PRM', 'Payroll Regional Lead', 'Payroll Team Lead')
    group by 1
),

oshd_epics_child_info as (
    select
        issues.issue_id,
        issues.epic_issue_id,
        issues.created_at,
        coalesce(issues.resolved_at, current_timestamp) as resolved_date_or_now,
        parent.ops_service_help_desk_subgroup as parent_service_help_desk_subgroup,
        lag(resolved_date_or_now) over (partition by issues.epic_issue_id order by issues.created_at asc) as previous_escalation_resolved_at

    from
        int_jira_issues as issues
        left join int_jira_issues as parent
            on issues.epic_issue_id = parent.issue_id
    where
        issues.epic_issue_id is not null
        and issues.project_key in ('OSHD', 'COHD')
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

core_ops_slas as (
    select
        issue_id,
        max(iff(sla_name = 'Department Resolution Time', sla_stop_time, null)) as department_resolution_time_stop_time,
        boolor_agg(case
            when sla_name in (
                'Core Operations - First Response Time',
                'Time to response - Ticket re-opened - SLA restarted'
            ) then is_sla_breached
        end) as is_coreops_sla_response_breached,
        boolor_agg(case
            when sla_name in (
                'Core Operations - Total Resolution Time',
                'Time to Resolution - Ticket re-opened - SLA restarted',
                'Core Operations - Operating Resolution Time'
            ) then is_sla_breached
        end) as is_coreops_sla_resolution_breached,
        boolor_agg(case
            when sla_name in (
                'Core Operations - First Response Time',
                'Time to response - Ticket re-opened - SLA restarted',
                'Core Operations - Total Resolution Time',
                'Time to Resolution - Ticket re-opened - SLA restarted',
                'Core Operations - Operating Resolution Time'
            ) then is_sla_breached
        end) as is_any_coreops_sla_breached
    from
        int_jira_slas
    group by 1
),

zd_escalated_domain as (
    select
        jira_links.jira_issue_id,
        rc_mapping.zd_rc_0_domain as zd_escalated_ticket_domain
    from
        int_jira_zendesk_links as jira_links
        left join zendesk_tickets as rc_mapping
            on jira_links.ticket_id = rc_mapping.ticket_id
    where rc_mapping.zd_rc_0_domain is not null
    qualify row_number() over (partition by jira_links.jira_issue_id order by jira_links.jira_link_created_at asc) = 1
),

voters_list as (
    select
        i.issue_id,
        trim(f.value) as voter
    from int_jira_issues as i,
        lateral flatten(input => split(i.customfield_14117_voters, ',')) as f
),

voters_list_dept as (
    select
        vl.issue_id,
        listagg(distinct org.department, ', ') as customfield_14117_voters_departments
    from voters_list as vl
        left join jira_user as ju
            on vl.voter = ju.user_name
        left join deel_org_chart as org
            on ju.email = org.deel_work_email
    group by vl.issue_id --noqa
),

l3_assignee_org as (
    -- user may have multiple accounts on jira
    -- creating this CTE to ensure we don't duplicate the data when joinin with org chart
    select
        issues.issue_id,
        ju.user_name,
        org.department,
        org.manager_deel_work_email,
        org.manager_name
    from int_jira_issues as issues
        inner join jira_user as ju
            on issues.customfield_15989_l3_assignee = ju.user_name
        inner join deel_org_chart as org
            on ju.email = org.deel_work_email
    where not ju.is_user_account_deactivated
    qualify row_number() over (partition by issues.issue_id order by ju.user_name asc) = 1
),

final as (
    select

        -- IDs
        issues.issue_id,
        issues.parent_id,
        issues.epic_issue_id,
        issues.top_epic_issue_id,
        issues.deel_user_profile_id,
        ic.organization_id as contract_organization_id,
        issues.contract_oid,
        issues.ea_redlining_organization_id,
        issues.ea_redlining_contract_oid,
        issues.gm_contract_id,
        issues.opsf_simplesat_id,
        issues.pci_worker_id,

        -- Strings
        issues.issue_key,
        issues.issue_summary,
        issues.issue_description,
        issues.risk_issue_summary,
        issues.risk_issue_description,
        issues.resolution,
        issues.project_key,
        issues.project_name,
        issues.project_category,
        issues.creator_name,
        issues.creator_email,
        issues.assignee_name,
        issues.assignee_email,
        issues.reporter_name,
        issues.reporter_email,
        issues.reporter_groups,
        issues.form_name,
        issues.lead_name,
        issues.is_user_group_dev,
        issues.priority,
        issues.priority_order,
        issues.status_category,
        issues.status_name,
        case
            when
                issues.project_key = 'OSHD' and issues.issue_type = 'Subtask' and issues.escalated_to is not null
                then 'Escalated from ' || epics_childs.parent_service_help_desk_subgroup
            else issues.issue_type
        end as issue_type,
        issues.created_date_category,
        issues.bug_discovered_on,
        issues.epic_name,
        issues.epic_key,
        issues.top_epic_name,
        issues.top_epic_key,
        issues.has_code_changes,
        issues.issue_category,
        issues.team_handling,
        issues.oshd_team_handling,
        issues.target_kpi,
        issues.ticket_size,
        issues.impact_field,
        issues.product_bug_type,
        issues.production_bug,
        issues.client_name_requester,
        issues.legal_request_type,
        issues.incorrectly_requested,
        issues.corresponding_type_of_this_request,
        issues.decline_reason,
        issues.assigned_region_legal,
        issues.contractor_email,
        issues.clients_email,
        issues.sla_starting_timer_category,
        issues.team_owning_the_request,
        issues.oshd_tier,
        issues.product_team_owning_oshd_issue,
        issues.oshd_cause,
        issues.oshd_notes,
        issues.oshd_issue_sub_category,
        issues.oshd_level,
        issues.oshd_subcategory,
        issues.oshd_gap_type,
        issues.oshd_is_bug,
        issues.first_status_update,
        issues.first_status_updated_by_user,
        issues.last_status_updated_by_user,
        issues.employment_country,
        issues.oshd_country,
        issues.customer_size,
        issues.ec_team,
        issues.high_value,
        issues.admin_link_to_the_profile,
        issues.oshd_request_type2,
        issues.withdrawal_provider,
        issues.withdrawal_currency,
        issues.eor_main_category,
        issues.what_is_lacking_escalation_reason,
        issues.what_is_lacking_author_name,
        issues.what_type_of_access_is_required,
        issues.what_type_of_access_is_required_author_name,
        issues.reasons_for_handover,
        issues.reasons_for_handover_author_name,
        issues.contractor_name,
        issues.product_line_assignment,
        issues.payroll_month,
        issues.was_this_false_alarm,
        issues.zd_escalator,
        issues.zd_escalator_team,
        issues.zd_escalator_pod,
        issues.release_status,
        issues.release_pm,
        issues.product_ops,
        issues.release_tier,
        issues.gtm_item,
        issues.financial_implications,
        issues.caused_by_issue_financial_implications,
        issues.gtm_product_vertical,
        issues.gtm_product_sla_compliance,
        issues.gtm_product_governance_compliance,
        issues.gtm_product_governance_epic_delays,
        issues.gtm_product_governance_closed_tickets,
        issues.gtm_stakeholder_governance_closed_tickets,
        issues.gtm_successful_compliance,
        issues.gtm_ticket_type,
        issues.gtm_stakeholder_ticket_type,
        issues.gtm_stakeholder_governance_team_level_compliance,
        issues.gtm_product_team,
        issues.gtm_release_type,
        issues.gtm_rollout_plan,
        issues.gtm_product_feature,
        issues.product_feature_product_team,
        issues.product_feature_product_vertical,
        issues.product_feature_product_manager,
        issues.product_feature_product_head,
        issues.product_feature_product_director,
        issues.product_feature_engineering_manager,
        issues.product_feature_engineering_director,
        issues.gtm_this_ticket_is_related_to,
        issues.gtm_pmm,
        issues.gtm_product_ops_pf,
        issues.gtm_product_director,
        issues.gtm_product_head,
        issues.gtm_product_ops_manager,
        issues.gtm_product_ops_gtm,
        issues.gtm_product_data_analyst,
        issues.gtm_engineering_manager,
        issues.gtm_engineering_director,
        issues.gtm_lead_product_ops,
        issues.gtm_product_designer,
        issues.gtm_lead_designer,
        issues.gtm_design_director,
        issues.gtm_success_metric,
        issues.gtm_looker_metric,
        issues.gtm_success_status,
        issues.gtm_who_is_impacted,
        issues.gtm_who_is_impacted_additional_details,
        issues.gtm_who_is_not_impacted,
        issues.gtm_rollout_plan_details,
        issues.gtm_confirm_if_any_implications_associated,
        issues.gtm_release_friendly_name,
        issues.customfield_10890_documentation_gtm,
        issues.gtm_comms_notes,
        issues.gtm_compliance_related_details,
        issues.gtm_release_impact_scale,
        issues.customfield_10820_gtm_release_figma_link,
        issues.customfield_14454_operational_impact,
        issues.customfield_18561_mkt_client_change_log,
        issues.customfield_19188_product_mkt_risk_score_tech,
        issues.customfield_19189_pmm_poc,
        issues.customfield_19190_additional_pmm_poc,
        issues.number_of_questions_processed,
        issues.number_of_questions_in_questionnaire,
        issues.customfield_15142_number_of_questions_escalated,
        issues.customfield_14061_select_the_applicable_solution,
        issues.customfield_12850_sfdc_link,
        issues.customfield_21136_google_drive_link,
        issues.customfield_21137_skypher_link,
        issues.customfield_19518_monthly_automation_hours,
        issues.all_countries,
        issues.payroll_product_area,
        issues.customfield_16649_deel_payroll_product_area,
        issues.customfield_16672_deel_payroll_product_line,
        issues.global_payroll_area,
        issues.global_payroll_urgency,
        issues.ea_redlines,
        issues.redlining_type,
        issues.admin_contract_link,
        coalesce(issues.issue_domain, zd_domain.zd_escalated_ticket_domain) as issue_domain,
        issues.customer_tier,
        issues.components_health,
        issues.des_figma_status,
        issues.des_deel_ui_status,
        issues.des_documentation_status,
        issues.gm_country,
        issues.gm_internal_visa,
        issues.gm_request_type,
        issues.gm_request_subtype,
        issues.escalation_onhold_on_other_team,
        issues.rr_department,
        issues.rr_what_kind_of_op_risk,
        issues.rr_kind_of_third_party_risk,
        issues.rr_kind_of_tech_risk,
        issues.rr_kind_of_data_risk,
        issues.rr_kind_of_regulotaroy_risk,
        issues.rr_kind_of_data_breach,
        issues.rr_description_of_impact,
        issues.rr_impact_type,
        issues.rr_risk_severity,
        issues.rr_risk_probability,
        issues.rr_actions_taken_to_remedy,
        issues.rr_describe_actions_taken,
        issues.rr_describe_planned_actions,
        issues.rr_final_risk_event_score,
        issues.rr_risk_manager_name,
        issues.rr_risk_owner_name,
        issues.rr_mass_terminations,
        issues.rr_risk_type,
        issues.rr_product_area,
        issues.rr_team,
        issues.rr_slack_channel,
        issues.customfield_24006_event_taxonomy_l1,
        issues.customfield_24007_event_taxonomy_l2,
        issues.customfield_24008_cause_taxonomy_l1,
        issues.customfield_24009_cause_taxonomy_l2,
        issues.customfield_24010_impact_taxonomy_l1,
        issues.customfield_24011_impact_taxonony_l2,
        issues.customfield_24336_which_events_best_represent_this_risk,
        issues.customfield_24337_how_many_workers_affected_payroll,
        issues.customfield_24338_how_this_risk_impact_operations,
        issues.customfield_24339_potential_impact_of_this_risk,
        issues.customfield_24340_could_legal_audit_lead_to_penalties,
        issues.customfield_24341_legal_audit_affect_our_brand,
        issues.customfield_24342_scope_of_legal_audit,
        issues.customfield_24343_identify_impact,
        issues.customfield_24344_how_many_workers_affected_data,
        issues.customfield_24345_what_data_was_exposed,
        issues.customfield_24346_how_affect_brand_externally,
        issues.customfield_24347_data_breach_consequences,
        issues.customfield_24348_how_many_users_impacted,
        issues.customfield_24349_nature_of_the_activity,
        issues.customfield_24350_financial_impact,
        issues.customfield_24351_how_many_workers_impacted,
        issues.customfield_24352_financial_losses,
        issues.customfield_24353_disrupt_operations,
        issues.customfield_24354_damage_reputation,
        issues.onhold_on_other_team,
        issues.manual_redlines_ea_change_required,
        issues.off_platform_redlining_level,
        issues.l2_and_l3_main_or_sub_category,
        issues.customfield_10768_google_doc_link,
        issues.customfield_14047_opendeel_article,
        issues.customfield_14521_sop_tier,
        issues.customfield_14534_sop_team_lead,
        issues.customfield_14542_sop_central_qa_poc,
        issues.customfield_15989_l3_assignee,
        issues.customfield_21993_l3_decline_reason,
        issues.customfield_21994_l3_resolution_reason,
        issues.sop_team,
        issues.sop_escalate_to,
        issues.cxaa_request_type,
        issues.cxaa_root_cause,
        issues.cxaa_root_cause_comment,
        issues.cxaa_system,
        issues.cxaa_system_subcategory,
        issues.cx_exnablement_pod_role,
        issues.cx_request_type_training,
        issues.pf_client,
        issues.pf_client_admin_link,
        issues.pf_client_tier,
        issues.pf_client_arr,
        issues.pf_churn_risk_score,
        issues.pf_churn_risk_justification,
        issues.pf_description,
        issues.pf_desired_solution,
        issues.pf_csm_priority_score,
        issues.pf_csm_priority_justification,
        issues.pf_product_vertical,
        issues.pf_business_unit,
        issues.pf_feature_location,
        issues.pf_possible_disadvantages,
        issues.pf_jira_zd_link,
        issues.pf_growth_opp,
        issues.pf_product_category,
        issues.pf_product_category_per_pm,
        issues.pf_product_subcategory_per_pm,
        issues.pf_exception_triggered,
        issues.pf_impact_calculation,
        issues.pf_cumulative_arr,
        issues.customfield_14652_pf_declining_reason,
        issues.customfield_12995_current_workaround,
        issues.customfield_15127_count_votes,
        issues.customfield_15690_cumulative_count_of_votes,
        issues.customfield_14117_voters,
        issues.customfield_12811_supporting_link,
        vld.customfield_14117_voters_departments,
        issues.customfield_15921_is_revenue_at_risk,
        issues.customfield_15922_is_the_order_form_signed,
        issues.customfield_15923_of_revenue_at_risk_amount,
        issues.customfield_15924_od_revenue_at_risk_due_date,
        issues.customfield_15925_pg_causing_revenue_at_risk,
        issues.customfield_15954_cal_revenue_at_risk,
        issues.customfield_15955_status_revenue_at_risk,
        issues.customfield_23249_do_you_know_pf_owner,
        issues.customfield_19254_success_plan_gsid,
        issues.customfield_15990_is_revenue_at_risk_feedback_or_escalation,
        issues.pci_interview_type,
        issues.pci_product_vertical,
        issues.pci_product_team_list,
        issues.pci_interview_insights,
        issues.pci_interview_recording_link,
        issues.pci_interview_outcome,
        issues.pci_client_name,
        issues.pci_worker_name,
        issues.pci_comment1,
        issues.pci_comment2,
        issues.pci_comment3,
        issues.pci_comment4,
        issues.pci_comment5,
        issues.pci_url5,
        issues.pci_url4,
        issues.pci_url3,
        issues.pci_url2,
        issues.pci_url1,
        issues.pci_product_client_is_using,
        issues.pci_marketing_question_1,
        issues.pci_marketing_question_2,
        issues.pci_marketing_question_3,
        issues.pci_incentive_source,
        issues.pf_reporter_team,
        issues.pf_product_team,
        issues.pf_closed_lost_deal_link,
        issues.pf_product_roadmap_candidate_for,
        issues.opsf_business_unit,
        issues.opsf_churn_risk_score,
        issues.opsf_type_of_issue,
        issues.opsf_issue_manager,
        issues.opsf_issue_owner,
        issues.opsf_program,
        issues.opsf_client_name,
        issues.opsf_customer_email,
        issues.opsf_nps_issue_type,
        issues.opsf_nps_status,
        issues.opsf_nps_user_comment,
        issues.opsf_nps_user_turned_promoter,
        issues.opsf_nps_first_call_result,
        issues.opsf_nps_first_email_result,
        issues.opsf_nps_second_call_result,
        issues.customfield_14572_ai_nps_case_summary,
        issues.opsf_support_fast_lane_type,
        issues.opsf_support_fast_lane_reason,
        issues.opsf_support_fast_lane_request_type,
        issues.opsf_support_fast_lane_link,
        issues.opsf_support_fast_lane_customer_email,
        issues.opsf_support_fast_lane_awaiting_action_from,
        issues.opsf_support_fast_lane_decline_reason,
        issues.opsf_case_summary,
        issues.opsf_support_fast_lane_what_went_wrong,
        issues.opsf_support_fast_lane_rc_contributor,
        issues.opsf_gtm_fast_lane_customer_type,
        issues.opsf_gtm_fast_lane_question_topic,
        issues.opsf_gtm_fast_lane_salesforce_stage,
        issues.opsf_company_trust_status_category,
        issues.opsf_company_trust_escalation_topic,
        issues.opsf_company_trust_severity,
        issues.opsf_company_trust_rating,
        issues.opsxqa_clear_explanation,
        issues.opsxqa_expectations,
        issues.opsxqa_empathy,
        issues.opsxqa_tone_of_voice,
        issues.opsxqa_record_keeping,
        issues.opsxqa_broken_process,
        issues.opsxqa_severity_impact,
        issues.opsxqa_remedial_action_required,
        issues.opsxqa_employee_profile,
        issues.opsxqa_completed_on_time,
        issues.opsxqa_activity_link,
        issues.opsxqa_activity_on_time,
        issues.opsxqa_activity_logged,
        issues.opsxqa_gp_pitched,
        issues.opsxqa_obm_deck_filled,
        issues.opsxqa_go_live_date_admin_date,
        issues.opsxqa_date_pushed_activity_logged,
        issues.opsxqa_submission_type,
        issues.opsxqa_free_form_question,
        issues.opsxqa_score,
        issues.opsxqa_client_id,
        issues.opsxqa_employee_id,
        issues.psd_payroll_root_cause,
        issues.psd_initial_ticket_quality,
        issues.psd_quality_label_reason,
        issues.embedded_payroll_bugs_id_link,
        issues.embedded_payroll_bugs_cycle_date,
        issues.embedded_payroll_tax_form,
        issues.embedded_payroll_area,
        issues.closed_disposition,
        issues.customfield_19968_payroll_cycle_blocked,
        issues.customfield_16664_deel_payroll_cycle_id,
        issues.customfield_10117_root_cause,
        issues.customfield_17673_sub_root_cause,
        issues.customfield_10905_legal_entity,
        issues.customfield_11302_complexity,
        issues.customfield_14813_legal_entity_admin_url,
        issues.customfield_16667_deel_payroll_contract_oids,
        issues.customfield_16669_entity_id,
        issues.customfield_17013_cycle_type,
        issues.customfield_17142_correction_and_amendment_type,
        issues.customfield_17670_us_tax_jurisdiction,
        issues.customfield_17671_taxops_pending,
        issues.customfield_17672_taxops_tax_type,
        issues.customfield_17674_touch_point,
        issues.customfield_17675_what_was_missing,
        issues.customfield_17676_access_to_reports,
        issues.customfield_17677_access_to_tools,
        issues.is_this_for_eor_or_gp,
        issues.fincrime_type_of_review_requested,
        issues.fincrime_type_of_fraud_incident,
        issues.fincrime_accounts_count,
        issues.custom_fincrime_ops_case_category,
        issues.opsf_client_segment,
        issues.opsf_issue_category,
        issues.opsf_admin_org_link,
        issues.opsf_account_owner_manager,
        issues.opsf_vitally_note_link,
        issues.opsf_escalation_outcome,
        issues.opsf_employee_full_name,
        issues.opsf_driver,
        issues.customfield_15156_operational_feedback_type,
        issues.global_mobility_work_reason,
        issues.global_mobility_ticket_category,
        issues.global_mobility_work_type,
        issues.global_mobility_quarter,
        issues.global_mobility_team,
        issues.global_mobility_environment,
        issues.gsc_okr_type,
        issues.gsc_expense_decision,
        issues.gsc_raised_by,
        issues.gsc_country,
        issues.gsc_channel_raised,
        issues.gsc_link_to_slack,
        issues.gsc_root_cause,
        issues.gsc_team_to_action,
        issues.gsc_status_of_the_request,
        issues.gsc_request_is_related_to,
        issues.gsc_volumes_to_be_processed,
        issues.gsc_contract_id,
        issues.gsc_peo_request_type,
        issues.gsc_peo_case_chosen,
        issues.gsc_quality_analyst,
        issues.gsc_team,
        issues.customfield_15077_gsc_qc_final_decision,
        issues.customfield_15078_gsc_process,
        issues.customfield_14900_gsc_rfp_root_cause,
        issues.customfield_15822_gsc_rfp_root_cause_2,
        issues.customfield_15823_gsc_rfp_root_cause_3,
        issues.customfield_11319_gsc_estimate_volumes_per_week_month,
        issues.customfield_11326_gsc_main_pocs_from_the_product_side,
        issues.customfield_11327_gsc_specific_country_is_impacted,
        issues.customfield_14746_gsc_total_time_saved_in_hours_per_month,
        issues.customfield_17710_requested_date_gsc_to_fill_in,
        issues.customfield_17711_launched_date_gsc_to_fill_in,
        issues.customfield_17712_slack_channel_gsc_to_fill_in,
        issues.customfield_17709_gsc_initiated_by,
        issues.customfield_17737_gsc_team_scope,
        issues.customfield_18068_gsc_type_of_process,
        issues.customfield_19023_gsc_rfp_escalation_team,
        issues.customfield_14678_gsc_frequency,
        issues.gsc_peo_preferred_go_live_date,
        issues.goisd_additional_score_1,
        issues.goisd_additional_score_2,
        issues.goisd_pto_start_date,
        issues.goisd_pto_end_date,
        issues.goisd_pto_days_requested,
        issues.goisd_pto_category,
        issues.customfield_19954_manager,
        issues.customfield_19955_deduction_type,
        issues.customfield_19956_link_to_bug_outage,
        issues.customfield_19957_link_to_hofy_support_ticket,
        issues.customfield_19958_link_to_project_output,
        issues.customfield_19959_other_link,
        issues.customfield_19979_event_time_confirmation,
        issues.customfield_19960_onb_support_process_affected,
        issues.customfield_19971_deduction_details,
        issues.customfield_19970_team_impact,
        issues.customfield_19947_client_name,
        issues.customfield_19948_case_link,
        issues.customfield_19949_country_of_employment,
        issues.customfield_19950_case_type,
        issues.customfield_19951_reason,
        issues.customfield_19952_source,
        issues.customfield_19953_organization_id,
        issues.customfield_19921_roi_result,
        issues.customfield_20640_blocked_reason,
        issues.customfield_10357_start_date,

        issues.ec_legal_watch_team,
        issues.ec_legal_responsible,
        issues.ec_hrx_responsible,
        issues.ec_prm_responsible,
        issues.ec_cfm_responsible,
        issues.ec_kt_responsible,
        issues.ec_bo_responsible,
        issues.ec_enablement_responsible,
        issues.ec_enablement_success_responsible,
        issues.ec_mobility_responsible,
        issues.ec_treasury_responsible,
        issues.list_of_impacted_users,
        issues.ec_compliance_category_multi,
        issues.ec_compliance_category,
        issues.ec_what_is_the_update,
        issues.ec_what_should_we_do,
        issues.ec_what_is_the_source,
        issues.ec_checklist,
        issues.ec_product_line_affected,
        issues.is_integration_request_new_or_existing,
        issues.integration_request_product,
        issues.integration_request_deel_hr,
        issues.integration_request_eor,
        issues.integration_request_gp,
        issues.integration_request_ic,
        issues.integration_request_peo,
        issues.integration_request_shield,
        issues.data_action_taken,
        issues.data_stakeholder_team,
        issues.customfield_10734_department_dtsd,
        issues.manual_long_process_category,
        issues.is_question_raised_in_accordance_to_gtm_fast_lane_criteria,
        issues.is_answer_to_the_request_available_in_open_deel,
        issues.customfield_15061_deal_desk_order_form_creation,
        issues.customfield_15361_deal_desk_order_form_solved,
        issues.customfield_17175_deal_desk_order_form_category,
        issues.customfield_17208_deal_desk_cpq_category,
        issues.customfield_19057_cpq_sync_fail_reason,
        issues.customfield_15068_status,
        issues.customfield_15069_poc,
        issues.customfield_15070_metric,
        issues.customfield_15072_mitigating_actions,
        issues.customfield_15073_metric_name,
        issues.customfield_15074_dashboard_link,
        issues.customfield_15080_issue_resolution_comment,
        issues.customfield_15726_competitor_escalation_outcome,
        issues.customfield_15624_contracts_products_consolidated,
        issues.customfield_15625_total_number_of_contracts_at_stake,
        issues.customfield_15626_total_arr_value_of_upsell_cross_sell,
        issues.customfield_15627_follow_up_reminder_date,
        issues.customfield_15628_reason_for_loss,
        issues.customfield_15756_describe_reason_for_loss,
        issues.customfield_16746_onboarding_success_plan_name,
        issues.customfield_16747_onboarding_success_plan_type,
        issues.customfield_16846_16748_onboarding_delay_category,
        issues.customfield_16779_onboarding_delay_summary,
        issues.customfield_16782_onboarding_delay_preventable_clarification,
        issues.customfield_16783_link_to_onboarding_escalation,
        issues.customfield_16812_onboarding_timeline_update_type,
        issues.customfield_16944_onboarding_escalations_category,
        issues.customfield_14897_product_vertical_system,
        issues.customfield_21069_root_cause,
        issues.customfield_21071_solution_category,
        issues.customfield_21072_proposed_improvements,
        issues.customfield_11252_domain,
        issues.customfield_10018_parent_link,
        issues.customfield_15161_request_from_which_team,
        issues.customfield_15162_complexity,
        issues.customfield_18105_slack_message_url,
        issues.customfield_18108_process_type,
        issues.customfield_18137_automation_explanation,
        issues.customfield_18139_zapier_flow_url,
        issues.customfield_18140_google_sheet_url,
        issues.customfield_18141_looker_url,
        issues.customfield_18142_other_url,
        issues.customfield_11224_customer_type,
        issues.customfield_11219_mass_comm_reason,
        issues.assignee_department,
        issues.assignee_direct_manager_email,
        issues.assignee_direct_manager_name,
        issues.customfield_20277_product_line,
        issues.customfield_20279_responsible_team,
        issues.customfield_20280_hours_saved,
        issues.customfield_20281_gap,
        issues.customfield_13386_reason_for_role,
        issues.customfield_18037_org_department_peop,
        issues.customfield_18040_country_peop,
        issues.customfield_18042_department_head_peop,
        issues.customfield_18064_region_peop,
        issues.customfield_18072_hrbp_job_title_peop,
        issues.customfield_18171_payroll_country_peop,
        issues.customfield_18172_payroll_region_peop,
        issues.customfield_18173_payroll_subregion_peop,
        issues.customfield_18174_payroll_entity_peop,
        issues.customfield_18062_hrbp_org_department_peop,

        report_org.department as reporter_department,
        report_org.manager_deel_work_email as reporter_direct_manager_email,
        report_org.manager_name as reporter_direct_manager_name,
        account_owner_org.department as account_owner_department,
        account_owner_org.manager_deel_work_email as account_owner_direct_manager_email,
        account_owner_org.manager_name as account_owner_direct_manager_name,
        l3_assignee_org.department as l3_assignee_department,
        l3_assignee_org.manager_deel_work_email as l3_assignee_direct_manager_email,
        l3_assignee_org.manager_name as l3_assignee_direct_manager_name,
        agg_epics_childs.assignees,
        gpe.legal_entity_name,
        case
            when
                issues.project_key in ('OSHD', 'COHD')
                and issues.issue_type = 'Subtask'
                and issues.escalated_to in ('Employee Experience', 'HR Experience')
                then 'Employee Experience Service Desk'
            when
                issues.project_key in ('OSHD', 'COHD') and issues.issue_type = 'Subtask' and issues.escalated_to = 'Engineering'
                then 'TechOps - Product Bug Reporting & Technical Operations Request'
            when
                issues.project_key in ('OSHD', 'COHD') and issues.issue_type = 'Subtask' and issues.escalated_to = 'Core Operations'
                then 'Core Operations Service Desk'
            when issues.project_key in ('OSHD', 'COHD') and issues.issue_type = 'Subtask' and issues.escalated_to = 'Legal' then 'Legal Service Desk'
            when
                issues.project_key in ('OSHD', 'COHD') and issues.issue_type = 'Subtask' and issues.escalated_to = 'Customer Success'
                then 'Customer Success Service Desk'
            when
                issues.project_key in ('OSHD', 'COHD') and issues.issue_type = 'Subtask' and issues.escalated_to = 'Fintech Operations'
                then 'Fintech Service Desk'
            when
                issues.project_key in ('OSHD', 'COHD') and issues.issue_type = 'Subtask' and issues.escalated_to = 'Expansion Operations'
                then 'Expansion Operations Service Desk'
            when
                issues.project_key in ('OSHD', 'COHD') and issues.issue_type = 'Subtask' and issues.escalated_to = 'Immigration and Mobility'
                then 'Immigration and Mobility Service Desk'
            else issues.ops_service_help_desk_subgroup
        end as ops_service_help_desk_subgroup,
        case
            when issues.project_key = 'OSHD' and issues.issue_type = 'Subtask' and issues.escalated_to is not null then 'escalated'
            when issues.project_key = 'OSHD' and issues.issue_type != 'Subtask' then 'main'
        end as oshd_main_or_escalated,
        tier_mapping.fintech_and_connectivity_team,
        tier_mapping.fintech_and_connectivity_oshd_tier,

        tier_mapping.documents_oshd_tier,
        tier_mapping.verification_oshd_tier,

        tier_mapping.payin_oshd_tier,
        tier_mapping.payin_oshd_tier_3,

        tier_mapping.payouts_contractors_oshd_tier,
        tier_mapping.payouts_eor_gp_payouts_oshd_tier,
        -- TODO: Add these in a later PR
        --tier_mapping.payouts_contractors_oshd_tier_3,
        --tier_mapping.payouts_eor_gp_payouts_oshd_tier_3,
        tier_mapping.payout_oshd_tier_3,

        tier_mapping.deel_card_oshd_tier,
        tier_mapping.deel_card_oshd_tier_3,
        tier_mapping.deel_advance_oshd_tier,
        tier_mapping.deel_advance_oshd_tier_3,
        tier_mapping.deel_undefined_card_and_advance_oshd_tier_3,

        tier_mapping.onboarding_oshd_tier,
        tier_mapping.platform_oshd_tier,
        tier_mapping.contracts_core_oshd_tier,
        tier_mapping.extra_oshd_tier,
        tier_mapping.shield_oshd_tier,
        tier_mapping.integrations_oshd_tier,
        tier_mapping.api_oshd_tier,
        tier_mapping.eor_oshd_tier,


        -- Numerics
        issues.story_points,
        issues.times_reopened,
        issues.hours_to_resolution,
        issues.days_open,
        issues.number_of_total_assignees,
        issues.number_of_total_escalated_to,
        issues.number_of_distinct_assignees,
        issues.number_of_distinct_escalated_to,
        issues.number_of_comments,
        issues.payroll_year,
        issues.amount_to_be_refunded,
        issues.zd_escalator_age,
        issues.ct_child_issues,
        issues.ct_closed_child_issues,
        issues.rr_usd_amount_financial_impact,
        issues.rr_number_of_users_affected,
        issues.rr_number_of_due_date_extensions,
        issues.rr_score_accuracy,
        issues.rr_quality_of_context,
        issues.customfield_14922_risk_mitigation_summary,
        issues.trend_analysis_category,
        issues.customfield_15964_trend_analysis_category_tech,
        issues.customfield_16614_trend_analysis_category_checkboxes,
        issues.customfield_16615_trend_analysis_category_dropdown,
        issues.customfield_20673_risk_term,
        issues.customfield_18299_risk_category,
        issues.count_linked_hoesd_issues,
        issues.opsf_nps_score,
        issues.opsf_arr,
        try_to_number(issues.opsf_org_id) as opsf_org_id,
        issues.gsc_weekly_score,
        issues.opsf_deel_credits_amount,
        issues.is_case_remediated,
        issues.if_not_remediated_explanation,
        issues.is_cs_preventable,
        issues.client_sentiment,
        issues.steps_taken_to_mitigate,
        issues.was_successful_upsell_or_cross_sell,
        issues.what_did_we_cross_sell,
        issues.reason_for_unsuccessful_upsell_or_cross_sell,
        issues.cross_sell_arr_added,
        issues.pf_times_duedate_updated,
        issues.customfield_14780_count_assignee_change,
        case
            when issues.project_key = 'OSHD' and issues.issue_type != 'Subtask' then epics_child_esca.number_of_escalated_tickets
        end as oshd_number_of_escalated_tickets,
        case
            when issues.project_key = 'OSHD' and issues.issue_type != 'Subtask' then epics_child_esca.duration_min_of_escalated_tickets
        end as oshd_duration_min_of_escalated_tickets,
        issues.timespent_on_ticket,
        issues.issue_urgency,
        issues.customfield_14963_sentry_project_type,
        issues.customfield_15041_sentry_environment,
        issues.customfield_14965_15044__sentry_code_owner,
        issues.customfield_14925_sentry_issue_link,
        issues.customfield_14970_sentry_datadog_link,
        issues.customfield_17014_sentry_issue_type,
        issues.all_countries_multiselect,
        issues.all_countries_multiselect_1,
        issues.all_countries_multiselect_2,
        issues.all_countries_multiselect_3,
        issues.all_states_multiselect_1,
        issues.all_states_multiselect_2,
        issues.embedded_payroll_root_cause,
        issues.customfield_14730_employer_registration_of_a_client_entity,
        issues.number_of_impacted_users,
        issues.customfield_16784_onboarding_escalation_qa_final_score,
        issues.customfield_10089_satisfaction_rating,
        issues.customfield_17406_offboarding_stage,
        issues.customfield_10407_reason_of_escalation,
        issues.customfield_17407_reason_for_offboarding,
        issues.customfield_23353_termination_path,
        issues.customfield_14642_new_entity_id,
        issues.customfield_18152_time_required_before_automation,
        issues.customfield_18153_time_required_after_automation,
        issues.customfield_19978_deduction_claim_in_mins,
        issues.customfield_20409_feature_adoption_baseline,
        issues.customfield_20410_feature_adoption_target,

        -- Booleans
        issues.is_assignee_account_deactivated,
        issues.is_reporter_account_deactivated,
        issues.was_escalated,
        issues.is_reporter_employee_experience,
        issues.is_customer_request,
        issues.does_the_fix_require_deployment,
        issues.is_l3_escalated,
        issues.sla_target_end,
        issues.rr_data_breach_has_occured,
        issues.was_ever_onhold_on_3rd_party,
        issues.was_ever_on_3rd_party_enquiry_status,
        issues.label_was_escalated_to_engineering,
        issues.label_was_escalated_to_fintechops,
        issues.label_was_escalated_to_techops,
        issues.label_was_declined,
        issues.label_was_reopened,
        issues.has_linked_hoesd_issues,
        issues.has_linked_dr_issues,
        issues.is_oshd_request_related_to_zd_ticket,
        issues.is_oshd_related_to_gp_onboarding_hris,
        issues.oshd_select_type_of_ticket,
        issues.is_opsf_nps_ai_response_related_to_phone_support,
        issues.is_platform_generated,
        issues.oshd_zendesk_root_cause,
        issues.cohd_region,
        issues.customfield_12636_reason_for_rejection,
        issues.is_legal_local_franchise_registration_required,
        issues.is_legal_payroll_registration_required,
        issues.opsf_has_deel_credits_applied,
        issues.is_msa_negotiated_in_ms_word_required,
        issues.gtm_release_require_comms_to_be_sent,
        issues.gtm_release_caused_by_compliance_reason,
        issues.is_pf_accepted,
        issues.customfield_14447_is_client_in_onboarding,
        issues.customfield_16780_onboarding_is_delay_category_confirmed,
        issues.customfield_16781_onboarding_is_delay_preventable_by_obm,
        issues.customfield_18066_gsc_is_for_specific_client,
        issues.customfield_18860_is_it_okr_related,
        issues.customfield_19455_is_compliance_update_related,
        issues.customfield_19089_changes_add_remove_feature,
        issues.customfield_19157_user_impact_benefits,
        issues.customfield_19158_is_change_related_to_comp_legal_sec,
        issues.customfield_19159_change_affects_customer_data,
        issues.customfield_19160_is_change_required_by_new_regulations,
        issues.customfield_19161_will_customer_inaction_result_in_risks,
        issues.customfield_19162_change_require_customer_action,
        issues.customfield_19163_changes_introduce_new_feature,
        issues.customfield_19164_release_affects_pre_built,
        issues.customfield_19165_requires_in_product_informational_content,
        issues.customfield_19166_release_has_major_ux_changes,
        issues.customfield_19167_release_is_revenue_generating,
        issues.customfield_19168_adds_new_earnings_information,
        issues.customfield_19169_add_items_for_you_today,
        issues.customfield_19170_adopting_a_product_framework,
        iff(ops_service_help_desk_subgroup = 'Core Operations Service Desk', core_ops_slas.is_coreops_sla_response_breached, null)
            as is_coreops_sla_response_breached,
        iff(ops_service_help_desk_subgroup = 'Core Operations Service Desk', core_ops_slas.is_coreops_sla_resolution_breached, null)
            as is_coreops_sla_resolution_breached,
        iff(ops_service_help_desk_subgroup = 'Core Operations Service Desk', core_ops_slas.is_any_coreops_sla_breached, null)
            as is_any_coreops_sla_breached,
        gpe.has_embedded_payroll_enabled,

        -- Dates
        issues.gsc_peo_prospect_confirmation_date,
        issues.pci_interview_date,
        issues.gtm_comms_date_1,
        issues.gtm_comms_date_2,
        issues.gtm_comms_date_3,
        issues.gtm_comms_date_4,
        issues.gtm_comms_date_5,
        issues.ec_compliance_announcement_date,
        issues.ec_compliance_release_date,
        issues.customfield_14552_compsd_team,
        issues.customfield_16749_onboarding_old_go_live_date,
        issues.customfield_16750_onboarding_new_go_live_date,
        issues.customfield_18104_expected_completion_date,
        issues.customfield_18154_sla_due_date,
        issues.customfield_16884_start_date,
        issues.customfield_16885_end_date,
        issues.customfield_19977_event_time,

        -- Timestamps
        issues.created_at,
        issues.resolved_at,
        issues.jira_display_resolved_at,
        issues.due_date,
        issues.customfield_15120_original_due_date,
        issues.ticket_start_date,
        issues.first_assigned_at,
        issues.sla_starting_timer,
        issues.first_response_time,
        issues.last_comment_date,
        issues.last_field_update_date,
        issues.first_status_update_at,
        issues.first_release_date,
        issues.current_release_date,
        issues.gm_visa_issuance_date,
        issues.gm_visa_expiration_date,
        issues.gm_pa_fee_invoice_issued_date,
        issues.gm_dep_fee_invoice_issued_date,
        issues.gm_doc_fee_invoice_issued_date,
        issues.gm_cancellation_fee_invoice_issued_date,
        issues.rr_due_date,
        issues.customfield_13563_rr_proposed_due_date,
        issues.pf_due_date,
        issues.pf_timestamp,
        issues.was_escalated_at,
        issues.epic_child_earliest_start_date,
        issues.epic_child_latest_end_date,
        issues.first_sprint_added_time,
        issues.gsc_weekly_score_week,
        issues.ec_kt_due_date,
        issues.ec_cfm_due_date,
        issues.ec_prm_due_date,
        issues.ec_legal_due_date,
        issues.ec_hrx_due_date,
        issues.ec_effective_date,
        issues.opsf_company_trust_customer_joined_date,
        issues.customfield_10090_satisfaction_rating_date,
        core_ops_slas.department_resolution_time_stop_time,

        -- Semi-structured data
        issues.stakeholders,
        issues.flag_if_any_of_the_following_apply_to_your_release,
        issues.release_type,
        issues.labels_array,
        issues.caused_by_issue_ids,
        issues.caused_by_issue_keys,
        issues.caused_by_issue_statuses,
        issues.gm_visa_type_array,
        ca.total_prms_per_country,
        ca.assigned_regional_leads_list,
        ca.assigned_team_leads_list

    from int_jira_issues as issues
        left join {{ ref('int_jira_deel__oshd_tier_mapping') }} as tier_mapping
            on issues.issue_id = tier_mapping.issue_id
        left join deel_org_chart as report_org
            on issues.reporter_email = report_org.deel_work_email
        left join deel_org_chart as account_owner_org
            on issues.opsf_account_owner_email = account_owner_org.deel_work_email
        left join l3_assignee_org as l3_assignee_org
            on issues.issue_id = l3_assignee_org.issue_id
        left join zd_escalated_domain as zd_domain
            on issues.issue_id = zd_domain.jira_issue_id
        left join core_ops_slas as core_ops_slas
            on issues.issue_id = core_ops_slas.issue_id
        left join oshd_epics_child_info as epics_childs
            on issues.issue_id = epics_childs.issue_id
        left join aggregated_oshd_epics_child_escalations as epics_child_esca
            on issues.issue_id = epics_child_esca.epic_issue_id
        left join aggregated_child_epics_info as agg_epics_childs
            on agg_epics_childs.epic_key = coalesce(issues.epic_key, issues.issue_key)
        left join int_contracts as ic
            on issues.contract_oid = ic.contract_oid
        left join dim_gp_entities as gpe
            on ic.client_legal_entity_id = gpe.payroll_legal_entity_id
        left join country_assignments as ca
            on coalesce(issues.employment_country, issues.all_countries_multiselect_3) = ca.country_name
        left join voters_list_dept as vld
            on issues.issue_id = vld.issue_id
)

select *
from
    final

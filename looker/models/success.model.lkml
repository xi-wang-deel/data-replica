connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/success/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/connectivity/ops_workbench/*/*fact_ops_workbench_tasks.view.lkml"
include: "/looker/views/connectivity/ops_workbench/*/*fact_ops_workbench_custom_fields.view.lkml"
include: "/looker/views/connectivity/ops_workbench/*/*fact_ops_workbench_daily_user_status.view.lkml"
include: "/looker/views/connectivity/ops_workbench/*/*fact_ops_workbench__team_roles.view.lkml"
include: "/looker/views/connectivity/ops_workbench/*/*fact_ops_workbench_process_templates.view.lkml"
include: "/looker/views/connectivity/ops_workbench/*/*fact_ops_workbench_process_steps.view.lkml"
include: "/looker/views/connectivity/ops_workbench/*/*fact_ops_workbench_task_notes.view.lkml"
include: "/looker/views/connectivity/ops_workbench/*/*fact_ops_workbench_task_zendesk_tickets.view.lkml"
include: "/looker/views/connectivity/ops_workbench/*/*fact_ops_workbench_task_jira_issues.view.lkml"

include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/*/*dim_legal_entity.view.lkml"
include: "/looker/views/core/*/*churn_and_retention.view.lkml"
include: "/looker/views/core/utilities/*/*dim_country.view.lkml"

include: "/looker/views/deel_growth/salesforce/*/*salesforce_users.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_opportunities.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_users.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_accounts.view.lkml"
include: "/looker/views/deel_growth/sales/*/*gong_user_activities.view.lkml"

include: "/looker/views/fintech/payments/*/*payment_issues.view.lkml"

include: "/looker/views/onboarding/documents/*/*fact_legal_entity_document_requests.view.lkml"
include: "/looker/views/onboarding/*/dim_signup_and_onboarding_entities.view.lkml"

include: "/looker/views/ops/jira/*/*fact_jira_issues.view.lkml"
include: "/looker/views/ops/jira/*/*fact_jira_slas.view.lkml"

include: "/looker/views/payroll/global_payroll/*/*dim_gp_entities.view.lkml"

include: "/looker/views/reporting/success/*/*rpt_big_dot_gtm_pipeline.view.lkml"
include: "/looker/views/reporting/success/*/*rpt_cs_headcount_planning.view.lkml"
include: "/looker/views/reporting/success/*/*rpt_cs_onboarding_readiness.view.lkml"
include: "/looker/views/reporting/success/*/*rpt_cs_reporting_tool_usage.view.lkml"
include: "/looker/views/reporting/success/*/*rpt_eor_termination_fact_jira.view.lkml"
include: "/looker/views/reporting/success/*/*rpt_ic_eor_offboardings.view.lkml"
include: "/looker/views/reporting/success/*/*rpt_gainsight_disengaged_clients.view.lkml"
include: "/looker/views/reporting/success/*/*rpt_onboarding_project.view.lkml"
include: "/looker/views/reporting/success/*/*rpt_scale_pooled_quarterly_reporting.view.lkml"
include: "/looker/views/reporting/success/*/*rpt_cs_ic_risk_smb_pooled.view.lkml"

################
#---EXPLORES---#
################

explore: churn_and_retention {
  hidden: yes
  description: "🚨 [DEPRECATED] This explore will be removed end of March 2025."
  view_label: "Churn Metrics Monthly"
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${churn_and_retention.organization_id} = ${dim_organization.organization_id} ;;
  }
  join: account_owner {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.owner_id} = ${account_owner.user_id} ;;
  }
  join: customer_success_manager {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.csm_id} = ${customer_success_manager.user_id} ;;
  }
  join: org_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.legal_entity_country_code} = ${org_country.alpha_2} ;;
  }
  join: dim_country {
    view_label:  "Contract Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${churn_and_retention.contract_country} = ${dim_country.alpha_2} ;;
  }
}

explore: cs_csat {
  label: "CSAT"
  view_label: "CSAT"
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${cs_csat.organization_id} ;;
  }
}

explore: cs_engagement {
  label: "CS Engagement"
  view_label: ">> 1.0. CS Engagement"
  always_filter:  {
    filters:  [reporting_timeframe: "month"]
  }
  sql_always_where: ${is_active_timeframe} ;;
  join: dim_organization {
    view_label: "1.1. Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_engagement.organization_id} = ${dim_organization.organization_id} ;;
  }
  join: csm {
    view_label: "1.2. CSM"
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_engagement.assigned_csm_owner_id} = ${csm.user_id} ;;
  }
  join: csm_manager {
    view_label: "1.3. CSM Manager"
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${csm.manager_id} = ${csm_manager.user_id} ;;
  }
  join: cs_workforce_management {
    view_label: "1.4. CS Workforce Management"
    type: left_outer
    relationship: many_to_one
    fields: [
      cs_workforce_management.reporting_date,
      cs_workforce_management.csm_id,
      cs_workforce_management.is_csm_ramping_up,
      cs_workforce_management.is_last_available_reporting_date
    ]
    sql_on:
      ${cs_engagement.reporting_date} = ${cs_workforce_management.reporting_date}
      and ${cs_engagement.account_csm_id} = ${cs_workforce_management.csm_id}
    ;;
  }
}

explore: cs_onboarding {
  fields: [
    ALL_FIELDS*,
    -dim_contracts.name,
    -dim_contracts.national_register_number,
    -dim_contracts.worker_name,
    -dim_contracts.worker_first_name,
    -dim_contracts.worker_last_name,
    -dim_contracts.worker_email,
    -dim_contracts.invited_worker_email,
    -dim_contracts.worker_signature
  ]
  description: "Note: Using fields from views with the warning sign (⚠️) may impact the accuracy of certain metrics - please avoid using fields from these views."
  label: "CS Onboarding"
  view_label: ">> 1.00. CS Onboarding"
  join: dim_organization {
    view_label: "1.01. Dim Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_onboarding.organization_id} = ${dim_organization.organization_id};;
  }
  join: dim_salesforce_user {
    from: salesforce_users
    view_label: "1.02. Dim Salesforce User (Owner)"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_onboarding.sf_owner_id} = ${dim_salesforce_user.user_id};;
  }
  join: gainsight_call_to_action {
    view_label: "1.03. GS Call to Action"
    type: left_outer
    relationship: one_to_many
    sql_on: ${cs_onboarding.success_plan_id} = ${gainsight_call_to_action.success_plan_id};;
  }
  join: dim_gp_entities {
    view_label: "1.04. Dim GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${cs_onboarding.entity_id};;
  }
  join: dim_legal_entity {
    view_label: "1.05. Dim Legal Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_onboarding.entity_id} = ${dim_legal_entity.legal_entity_id};;
  }
  join: dim_signup_and_onboarding_entities {
    view_label: "1.06. Dim Signup And Onboarding Steps"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_onboarding.entity_id} = ${dim_signup_and_onboarding_entities.legal_entity_id};;
  }
  join: fact_legal_entity_document_requests {
    view_label: "1.07. Fact Legal Entity Document️ Requests (⚠️ warning: changes granularity - check explore description ⚠️)"
    type: left_outer
    relationship: many_to_many
    sql_on: ${cs_onboarding.entity_id} = ${fact_legal_entity_document_requests.legal_entity_id};;
  }
  join: gainsight_activity_timeline {
    view_label: "1.08. GS Activity Timeline (⚠️ warning: changes granularity - check explore description ⚠️)"
    type: left_outer
    relationship: one_to_many
    sql_on: ${cs_onboarding.success_plan_id} = ${gainsight_activity_timeline.success_plan_id};;
  }
  join: dim_contracts {
    view_label: "1.09. Dim Contract (⚠️ warning: changes granularity - check explore description ⚠️)"
    type: left_outer
    sql_on: ${cs_onboarding.organization_id} = ${dim_contracts.organization_id};;
    relationship: many_to_many
  }
  join: fact_jira_issues {
    view_label: "1.10. Fact Jira Issues (⚠️ warning: changes granularity - check explore description ⚠️)"
    type: left_outer
    relationship: many_to_many
    sql_on:
      ${dim_contracts.contract_oid} = ${fact_jira_issues.contract_oid}
      or ${cs_onboarding.organization_id} = ${fact_jira_issues.ea_redlining_organization_id}
      or ${cs_onboarding.organization_id} = ${fact_jira_issues.opsf_org_id}
    ;;
  }
  join: jira_slas {
    from: fact_jira_slas
    view_label: "1.11. Fact Jira Slas (⚠️ warning: changes granularity - check explore description ⚠️)"
    type: left_outer
    sql_on: ${fact_jira_issues.issue_id} = ${jira_slas.issue_id};;
    relationship: one_to_many
  }
  join: rpt_cs_onboarding_readiness {
    view_label: "1.12. CS Onboarding Readiness"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_onboarding.success_plan_id} = ${rpt_cs_onboarding_readiness.success_plan_id};;
  }
  join: salesforce_opportunities {
    view_label: "1.13. Salesforce Opportunities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_onboarding.sf_opportunity_id} = ${salesforce_opportunities.opportunity_id};;
  }
  join: cs_csat {
    view_label: "1.14. CSAT"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_onboarding.success_plan_id} = ${cs_csat.success_plan_gs_id};;
  }
  join: opportunity_owner {
    from: salesforce_users
    view_label: "1.15. Opportunity Owner"
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_owner_id} = ${opportunity_owner.user_id};;
  }
}

explore: cs_tech_stack {
  label: "CS Tech Stack"
  description: "Note: Using fields from views with the warning sign (⚠️) may impact the accuracy of certain metrics - please avoid using fields from this view."
  view_label: ">> 1.0. CS Tech Stack"
  join: dim_organization {
    view_label: "1.1. Dim Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_tech_stack.organization_id} = ${dim_organization.organization_id} ;;
  }
  join: fact_success_organization_monthly {
    view_label: "1.2. Fact Success Organization Monthly"
    type: left_outer
    relationship: many_to_one
    fields: [
      fact_success_organization_monthly.reporting_month,
      fact_success_organization_monthly.organization_id,
      fact_success_organization_monthly.is_active_start_of_month,
      fact_success_organization_monthly.is_churning_end_of_month,
      fact_success_organization_monthly.saas_revenue_usd_,
      fact_success_organization_monthly.saas_revenue_usd_0m_,
      fact_success_organization_monthly.saas_revenue_usd_12m_,
      fact_success_organization_monthly.saas_revenue_usd,
      fact_success_organization_monthly.saas_revenue_usd_0m,
      fact_success_organization_monthly.saas_revenue_usd_12m,
      fact_success_organization_monthly.cumulative_total_escalations_6m_rolling_,
      fact_success_organization_monthly.count_organizations,
      fact_success_organization_monthly.count_organizations_active_start_of_month,
      fact_success_organization_monthly.count_organizations_churning,
      fact_success_organization_monthly.mrr,
      fact_success_organization_monthly.perc_organizations_churning,
      fact_success_organization_monthly.arr,
      fact_success_organization_monthly.saas_nrr,
      fact_success_organization_monthly.count_cumulative_total_escalations_6m_rolling,
    ]
    sql_on:
    dateadd('month', -1, date_trunc('month', to_date(${cs_tech_stack.reporting_date}))) = ${fact_success_organization_monthly.reporting_month_date}
    and ${cs_tech_stack.organization_id} = ${fact_success_organization_monthly.organization_id}
    ;;
  }
}

explore: cs_workforce_management {
  label: "[IN DEVELOPMENT] CS Workforce Management"
  view_label: ">> 1.0. CS Workforce Management"
  join: csm {
    view_label: "CSM"
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_workforce_management.csm_id} = ${csm.user_id} ;;
  }
  join: csm_manager {
    view_label: "CSM Manager"
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${csm.manager_id} = ${csm_manager.user_id} ;;
  }
}

explore: fact_ops_workbench_process_steps {
  label: "Ops Workbench Process Steps"
  view_label: "» Fact Ops Workbench Process Steps"

  join: fact_ops_workbench_tasks {
    view_label: "Tasks"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_ops_workbench_tasks.process_step_id} = ${fact_ops_workbench_process_steps.process_step_id} ;;
  }
}

explore: fact_ops_workbench_process_templates {
  label: "Fact Ops Workbench Process Templates"
  view_label: "» Fact Ops Workbench Process Templates"
}

explore: fact_ops_workbench_tasks {
  label: "Ops Workbench Tasks"
  view_label: "» Tasks"
  join: fact_ops_workbench_custom_fields {
    view_label: "Custom Fields"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_ops_workbench_tasks.task_id} = ${fact_ops_workbench_custom_fields.task_id} ;;
  }
  join: fact_ops_workbench_daily_user_status {
    view_label: "Daily user status"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_ops_workbench_tasks.ops_users_id} = ${fact_ops_workbench_daily_user_status.ops_users_id} ;;
  }
  join: fact_ops_workbench__team_roles {
    view_label: "Team Roles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_ops_workbench_tasks.assignee_id} = ${fact_ops_workbench__team_roles.user_id}
      and ${fact_ops_workbench_tasks.team_id} = ${fact_ops_workbench__team_roles.team_id};;
  }
  join: fact_ops_workbench_process_steps {
    view_label: "Long Process Tasks"
    type: left_outer
    relationship: one_to_one
    fields: [fact_ops_workbench_process_steps.process_id,
      fact_ops_workbench_process_steps.process_template_name,
      fact_ops_workbench_process_steps.process_name,
      fact_ops_workbench_process_steps.team_name]
    sql_on: ${fact_ops_workbench_tasks.process_step_id} = ${fact_ops_workbench_process_steps.process_step_id};;
  }
  join: payment_issues {
    view_label: "Payment Issues"
    relationship: many_to_one
    sql_on: ${fact_ops_workbench_tasks.source_id} = ${payment_issues.payment_issue_id} ;;
    fields: [
      is_eligible_for_provisional_credit,
      status,
      count_issues
    ]
  }
  join: fact_ops_workbench_task_jira_issues {
    view_label: "Jira Issues"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_ops_workbench_tasks.task_id} = ${fact_ops_workbench_task_jira_issues.task_id} ;;
  }
  join: fact_ops_workbench_task_zendesk_tickets {
    view_label: "Zendesk Tickets"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_ops_workbench_tasks.task_id} = ${fact_ops_workbench_task_zendesk_tickets.task_id} ;;
  }
  join: salesforce_users {
    view_label: "Salesforce Users"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_ops_workbench_tasks.created_by_user_email} = ${salesforce_users.email} ;;
  }
}

explore: ops_workbench_task_notes {
  from: fact_ops_workbench_tasks
  label: "Ops Workbench Task Notes"
  view_label: "» Tasks"
  join: fact_ops_workbench_task_notes {
    view_label: "Notes"
    type: left_outer
    relationship: one_to_many
    sql_on: ${ops_workbench_task_notes.task_id} = ${fact_ops_workbench_task_notes.task_id} ;;
  }
}

explore: fact_retention_worker_monthly {
  label: "[IN DEVELOPMENT] Worker Retention"
  view_label: "» Worker Retention"
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_retention_worker_monthly.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: fact_success_organization_monthly {
  label: "Fact Success Organization Monthly"
  view_label: ">> 1.0. Fact Success Organization Monthly"
  join: dim_organization {
    view_label: "1.1. Dim Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_success_organization_monthly.organization_id} = ${dim_organization.organization_id} ;;
  }
  join: cs_workforce_management {
    view_label: "1.2. CS Workforce Management"
    type: left_outer
    relationship: many_to_one
    fields: [
      cs_workforce_management.reporting_date,
      cs_workforce_management.reporting_month,
      cs_workforce_management.csm_id,
      cs_workforce_management.is_csm_ramping_up,
      cs_workforce_management.is_last_available_reporting_date,
      cs_workforce_management.is_last_available_reporting_date_of_month
    ]
    sql_on:
      ${fact_success_organization_monthly.reporting_month_date} = dateadd('month', -1, date_trunc('month', to_date(${cs_workforce_management.reporting_date})))
      and ${fact_success_organization_monthly.csm_id} = ${cs_workforce_management.csm_id}
    ;;
  }
}

explore: gainsight_activity_timeline {
  label: "Gainsight Activity Timeline"
  view_label: "Activity Timeline"
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gainsight_activity_timeline.organization_id} = ${dim_organization.organization_id} ;;
  }
  join: gong_user_activities {
    view_label: "Gong User Activity"
    type: left_outer
    relationship: one_to_many
    sql_on: ${gainsight_activity_timeline.conversation_key} = ${gong_user_activities.conversation_key} ;;
  }
  join: gong_user_activities_manager {
    from: salesforce_users
    view_label: "Gong User Activity Manager"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gong_user_activities.user_email} = ${gong_user_activities_manager.email} ;;
  }
  join: csm {
    view_label: "CSM Owner"
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${gainsight_activity_timeline.owner_email} = ${csm.email} ;;
    sql_where: ${csm.cs_role} in ('senior_csm', 'csm', 'associate_csm') ;;
  }
  join: csm_manager {
    view_label: "CSM Manager"
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${csm.manager_id} = ${csm_manager.user_id} ;;
  }
}

explore: gainsight_call_to_action {
  label: "Gainsight Call to Action"
  view_label: "Call to Action"
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gainsight_call_to_action.organization_id} = ${dim_organization.organization_id} ;;
  }
  join: dim_salesforce_user_cta {
    from: salesforce_users
    view_label: "Call to Action Owner"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gainsight_call_to_action.sf_owner_id} = ${dim_salesforce_user_cta.user_id} ;;
  }
  join: gainsight_task {
    view_label: "Task"
    type: left_outer
    relationship: one_to_many
    sql_on: ${gainsight_call_to_action.cta_id} = ${gainsight_task.cta_id} ;;
  }
}

explore: gainsight_success_plan {
  label: "Gainsight Success Plan"
  view_label: "Success Plan"
  join: dim_salesforce_user {
    view_label: "Success Plan Owner"
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${gainsight_success_plan.sf_owner_id} = ${dim_salesforce_user.user_id} ;;
  }
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gainsight_success_plan.organization_id} = ${dim_organization.organization_id} ;;
  }
  join: gainsight_call_to_action {
    view_label: "Call to Action"
    type: left_outer
    relationship: one_to_many
    sql_on: ${gainsight_success_plan.success_plan_id} = ${gainsight_call_to_action.success_plan_id} ;;
  }
  join: dim_salesforce_user_cta {
    from: salesforce_users
    view_label: "Call to Action Owner"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gainsight_call_to_action.sf_owner_id} = ${dim_salesforce_user_cta.user_id} ;;
  }
  join: gainsight_task {
    view_label: "Task"
    type: left_outer
    relationship: one_to_many
    sql_on: ${gainsight_call_to_action.cta_id} = ${gainsight_task.cta_id} ;;
  }
}

explore: gainsight_success_plan_history {
  label: "Gainsight Success Plans History"
  view_label: "SP History"
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gainsight_success_plan_history.organization_id} = ${dim_organization.organization_id};;
  }
  join: dim_salesforce_user_cta {
    from: salesforce_users
    view_label: "Owner"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gainsight_success_plan_history.sf_owner_id} = ${dim_salesforce_user_cta.user_id} ;;
  }
}

explore: paygroup_cases {
  label: "Paygroup Implementation Cases"
  view_label: "Paygroup Cases"
}

explore: payspace_managed_payroll {
  label: "Payspace Managed Payroll Cases"
  view_label: "Payspace Managed Payroll Cases"
}

explore: payspace_professional_services {
  label: "Payspace Professional Services Cases"
  view_label: "Payspace Professional Services Cases"
}

explore: rpt_big_dot_gtm_pipeline {
  label: "BigDOT GTM"
  view_label: "BigDOT GTM"
}

explore: rpt_cs_headcount_planning {
  label: "CS Headcount Planning"
  description: "This report is used to provide data on CSM headcounts, and support headcount planning decisions."
  view_label: ">> 1.0. CS Headcount Planning"
}

explore: rpt_cs_ic_risk_smb_pooled {
  label: "CS Risk SMB Pooled"
  description: "This report is used to identify organizations at risk based on IC/EOR contract activity, historical max contracts, current active contracts and recent deactivation."
  view_label: "CS Risk SMB Pooled"
}

explore: rpt_cs_onboarding_readiness {
  label: "CS Onboarding Readiness"
  description: "This report is used to provide data on success plans, and ultimately understand at what point were the clients actually ready to onboard."
  view_label: ">> 1.0. CS Onboarding Readiness"
  join: dim_organization {
    view_label: "1.1. Dim Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_cs_onboarding_readiness.organization_id} = ${dim_organization.organization_id};;
  }
  join: cs_onboarding {
    view_label: "1.2. CS Onboarding"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_cs_onboarding_readiness.unique_key} = ${cs_onboarding.unique_key};;
  }
  join: dim_gp_entities {
    view_label: "1.3. Dim GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_cs_onboarding_readiness.entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }
  join: dim_legal_entity {
    view_label: "1.4. Dim Legal Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_cs_onboarding_readiness.entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }
  join: dim_signup_and_onboarding_entities {
    view_label: "1.5. Entity Onboarding Steps"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_cs_onboarding_readiness.entity_id} = ${dim_signup_and_onboarding_entities.legal_entity_id} ;;
  }
  join: gainsight_activity_timeline {
    view_label: "1.6. GS Activity Timeline (⚠️ warning: changes granularity - check explore description ⚠️)"
    type: left_outer
    relationship: one_to_many
    sql_on: ${rpt_cs_onboarding_readiness.success_plan_id} = ${gainsight_activity_timeline.success_plan_id};;
  }
}

explore: rpt_cs_reporting_tool_usage {
  label: "CS Reporting Tool Usage"
  description: "This report is used to provide data on Reporting Tool usage."
  view_label: ">> 1.0. CS Reporting Tool Usage"
  join: dim_organization {
    view_label: "1.1. Dim Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_cs_reporting_tool_usage.organization_id} = ${dim_organization.organization_id};;
  }
}

explore: rpt_eor_termination_fact_jira {
  label: "EOR Termination Fact Jira"
  view_label: "EOR Termination Fact Jira"
}

explore: rpt_gainsight_disengaged_clients {
  label: "Gainsight Disengaged Clients"
  view_label: "Gainsight Disengaged Clients"
  always_filter:  {
    filters:  [reporting_timeframe: "month"]
  }
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_gainsight_disengaged_clients.organization_id} = ${dim_organization.organization_id};;
  }
}

explore: rpt_ic_eor_offboardings {
  label: "EOR IC Offboardings"
  view_label: "EOR IC Offboardings"
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_ic_eor_offboardings.organization_id} = ${dim_organization.organization_id}::text ;;
  }
}

explore: rpt_onboarding_project {
  label: "Onboarding Project"
  view_label: ">> 1.0. Onboarding Project"
  join: dim_organization {
    view_label: "1.1. Dim Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_onboarding_project.account_id} = ${dim_organization.account_id} ;;
  }
  join: cs_onboarding {
    view_label: "1.2. CS Onboarding"
    type: left_outer
    relationship: many_to_one
    sql_on:
      ${rpt_onboarding_project.success_plan_id} = ${cs_onboarding.success_plan_id} or ${rpt_onboarding_project.onboarding_project_id} = ${cs_onboarding.onboarding_project_id}
    ;;
  }
  join: rpt_cs_onboarding_readiness {
    view_label: "1.3. CS Onboarding Readiness"
    type: left_outer
    relationship: many_to_one
    sql_on:
      ${rpt_onboarding_project.success_plan_id} = ${rpt_cs_onboarding_readiness.success_plan_id}
    ;;
  }
  join: gainsight_activity_timeline {
    view_label: "1.4. Gainsight Activity Timeline (⚠️ warning: changes granularity ⚠️)"
    type: left_outer
    relationship: many_to_many
    sql_on:
      ${rpt_onboarding_project.success_plan_id} = ${gainsight_activity_timeline.success_plan_id}
    ;;
  }
  join: salesforce_accounts {
    view_label: "1.5. Salesforce Accounts"
    type: left_outer
    relationship: many_to_one
    sql_on:
      ${rpt_onboarding_project.account_id} = ${salesforce_accounts.account_id}
    ;;
  }
}

explore: rpt_scale_pooled_quarterly_reporting {
  label: "Scale Pooled Quarterly Reporting"
  view_label: ">> 1.0. Scale Pooled Quarterly Reporting"
  join: dim_organization {
    view_label: "1.1. Dim Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_scale_pooled_quarterly_reporting.organization_id} = ${dim_organization.organization_id};;
  }
}

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

named_value_format: currency_value_format_2dec {
  value_format: "$0"
  # strict_value_format: yes
}

named_value_format: duration_minutes {
  value_format: "0.0 \" min\""
}

named_value_format: duration_hours {
  value_format: "0.0 \" h\""
}

named_value_format: duration_days {
  value_format: "0.0 \" d\""
}

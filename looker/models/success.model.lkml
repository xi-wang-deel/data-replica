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

include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/*/*dim_legal_entity.view.lkml"
include: "/looker/views/core/*/*churn_and_retention.view.lkml"
include: "/looker/views/core/utilities/*/*dim_country.view.lkml"

include: "/looker/views/deel_growth/salesforce/*/*salesforce_users.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_opportunities.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*customer_success_manager.view.lkml"


include: "/looker/views/onboarding/documents/*/*fact_legal_entity_document_requests.view.lkml"
include: "/looker/views/fintech/payments/*/*payment_issues.view.lkml"
include: "/looker/views/onboarding/*/dim_signup_and_onboarding_entities.view.lkml"

include: "/looker/views/payroll/global_payroll/*/*dim_gp_entities.view.lkml"

include: "/looker/views/reporting/success/*/*rpt_big_dot_gtm_pipeline.view.lkml"
include: "/looker/views/reporting/success/*/*rpt_eor_termination_fact_jira.view.lkml"
include: "/looker/views/reporting/success/*/*rpt_ic_eor_offboardings.view.lkml"
include: "/looker/views/reporting/success/*/*rpt_gainsight_disengaged_clients.view.lkml"


################
#---EXPLORES---#
################

explore: churn_and_retention {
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
    from: customer_success_manager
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

explore: vitally_objects {
  label: "CS Leaderboard"
  view_label: "CS Leaderboard"
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${vitally_objects.organization_id} ;;
  }
  join: salesforce_users {
    type: left_outer
    relationship: many_to_one
    sql_on: ${vitally_objects.assignee_email} = ${salesforce_users.email} ;;
  }
}

explore: csat_typeform {
  label: "CSAT Typeform"
  view_label: "CSAT Typeform"
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${csat_typeform.organization_id} ;;
  }
  join: dim_salesforce_user {
    from: salesforce_users
    view_label: "Salesforce User (Manager Details)"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_salesforce_user.email} = ${csat_typeform.manager_email} ;;
  }
}

explore: vitally_projects_api {
  label: "Vitally Projects"
  view_label: "Vitally Projects"
  join: vitally_tasks_api {
    view_label: "Vitally Tasks"
    type: left_outer
    relationship: one_to_many
    sql_on: ${vitally_projects_api.project_id} = ${vitally_tasks_api.project_id} ;;
  }
  join: csat_typeform {
    view_label: "CSAT Typeform (Global Payroll ONLY)"
    type: left_outer
    relationship: one_to_many
    sql_on: ${vitally_projects_api.project_org_country_key} = ${csat_typeform.org_country_key}
      and ${vitally_projects_api.project_category_id} = 'cbdddb48-6774-438f-b6a6-a3256d815e0d' ;;
  }
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${vitally_projects_api.organization_id} = ${dim_organization.id} ;;
  }
  join: dim_salesforce_user {
    from: salesforce_users
    view_label: "Vitally Project Owner"
    type: left_outer
    relationship: many_to_one
    sql_on: ${vitally_projects_api.project_owner_email} = ${dim_salesforce_user.email} ;;
  }
  join: dim_salesforce_user__task {
    from: salesforce_users
    view_label: "Vitally Task Assignee"
    type: left_outer
    relationship: many_to_one
    sql_on: ${vitally_tasks_api.task_assignee_email} = ${dim_salesforce_user__task.email} ;;
  }
}

explore: vitally_tasks_api {
  label: "Vitally Tasks"
  view_label: "Vitally Tasks"
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${vitally_tasks_api.organization_id} = ${dim_organization.id} ;;
  }
  join: dim_salesforce_user {
    view_label: "Vitally Task Assignee"
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${vitally_tasks_api.task_assignee_email} = ${dim_salesforce_user.email} ;;
  }
}

explore: vitally_notes_api {
  label: "Vitally Notes"
  view_label: "Vitally Notes"
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${vitally_notes_api.organization_id} = ${dim_organization.id} ;;
  }
  join: dim_salesforce_user {
    from: salesforce_users
    view_label: "Vitally Note Assignee"
    type: left_outer
    relationship: many_to_one
    sql_on: ${vitally_notes_api.note_assignee_email} = ${dim_salesforce_user.email} ;;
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

explore: gainsight_activity_timeline {
  label: "Gainsight Activity Timeline"
  view_label: "Activity Timeline"
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gainsight_activity_timeline.organization_id} = ${dim_organization.organization_id} ;;
  }
  join: dim_salesforce_user {
    from: salesforce_users
    view_label: "Activity Timeline Owner"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gainsight_activity_timeline.sf_owner_id} = ${dim_salesforce_user.user_id} ;;
  }
}

explore: cs_activity_monthly {
  label: "[IN DEVELOPMENT] CS Activity Monthly"
  view_label: "CS Activity Monthly"
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_activity_monthly.organization_id} = ${dim_organization.organization_id}::text ;;
  }
  join: dim_salesforce_user {
    from: salesforce_users
    view_label: "Salesforce Owner"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_activity_monthly.sf_owner_id} = ${dim_salesforce_user.user_id} ;;
  }
}

explore: cs_onboarding {
  description: "Note: Using fields from views with the warning sign (⚠️) may impact the accuracy of certain metrics. Please avoid using fields from this view."
  label: "[IN DEVELOPMENT] CS Onboarding"
  view_label: ">> 1.0. CS Onboarding"
  join: dim_organization {
    view_label: "1.1. Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_onboarding.organization_id} = ${dim_organization.organization_id} ;;
  }
  join: dim_salesforce_user {
    from: salesforce_users
    view_label: "1.2. Salesforce Owner"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_onboarding.sf_owner_id} = ${dim_salesforce_user.user_id} ;;
  }
  join: gainsight_call_to_action {
    view_label: "1.3. Call to Action"
    type: left_outer
    relationship: one_to_many
    sql_on: ${cs_onboarding.success_plan_id} = ${gainsight_call_to_action.success_plan_id} ;;
  }
  join: dim_gp_entities {
    view_label: "1.4. Global Payroll Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${cs_onboarding.entity_id} ;;
  }

  join: dim_legal_entity {
    view_label: "1.5. Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_onboarding.entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_signup_and_onboarding_entities {
    view_label: "1.6. Entity Onboarding Steps"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_onboarding.entity_id} = ${dim_signup_and_onboarding_entities.legal_entity_id} ;;
  }

  join: fact_legal_entity_document_requests {
    view_label: "9.9. Entity Documents️ (⚠️ warning: changes granularity - check explore description ⚠️))"
    type: left_outer
    relationship: many_to_many
    sql_on: ${cs_onboarding.entity_id} = ${fact_legal_entity_document_requests.legal_entity_id} ;;
  }
}

explore: cs_tech_stack {
  label: "[IN DEVELOPMENT] CS Tech Stack"
  description: "Note: Using fields from views with the warning sign (⚠️) may impact the accuracy of certain metrics. Please avoid using fields from this view."
  view_label: ">> 1.0. CS Tech Stack"
}

explore: cs_workforce_management {
  label: "[IN DEVELOPMENT] CS Workforce Management"
  view_label: ">> 1.0. CS Workforce Management"
}

explore: cs_engagement {
  label: "[IN DEVELOPMENT] CS Engagement"
  view_label: "CS Engagement"
  always_filter:  {
    filters:  [reporting_timeframe: "month"]
  }
  sql_always_where: ${is_active_timeframe} ;;
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_engagement.organization_id} = ${dim_organization.organization_id} ;;
  }
  join: dim_salesforce_user {
    from: salesforce_users
    view_label: "Assigned CSM Owner"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_engagement.assigned_csm_owner_id} = ${dim_salesforce_user.user_id} ;;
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

explore: rpt_big_dot_gtm_pipeline {
  label: "BigDOT GTM"
  view_label: "BigDOT GTM"
}

explore: rpt_eor_termination_fact_jira {
  label: "EOR Termination Fact Jira"
  view_label: "EOR Termination Fact Jira"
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
    sql_on: ${fact_ops_workbench_tasks.task_id} = ${fact_ops_workbench_process_steps.task_id};;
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
}

explore: fact_ops_workbench_process_templates {
  label: "Fact Ops Workbench Process Templates"
  view_label: "Fact Ops Workbench Process Templates"
}

explore: fact_ops_workbench_process_steps {
  label: "Ops Workbench Process Steps"
  view_label: "Fact Ops Workbench Process Steps"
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

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}
named_value_format: currency_value_format_2dec {
  value_format: "$0"
  # strict_value_format: yes
}

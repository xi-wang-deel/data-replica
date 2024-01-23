connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_success/*.view.lkml"
include: "../views/dbt_success/*/*.view.lkml"
include: "../views/dbt_product/integrations/*/*.view.lkml"
include: "../views/dbt_workbench/fact_ops_workbench_tasks.view.lkml"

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
    from: dim_salesforce_user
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
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${vitally_objects.assignee_email} = ${salesforce_users.user_email} ;;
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
    view_label: "Salesforce User (Manager Details)"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_salesforce_user.user_email} = ${csat_typeform.manager_email} ;;
  }
}

explore: pts_contracts {
  label: "PTS Contracts"
  view_label: "PTS Contracts"
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${pts_contracts.organization_id} ;;
  }
  join: salesforce_users {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.sf_onboarding_manager_id} = ${salesforce_users.user_id} ;;
  }
  join: org_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${org_country.alpha_2} ;;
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
    view_label: "Vitally Project Owner"
    type: left_outer
    relationship: many_to_one
    sql_on: ${vitally_projects_api.project_owner_email} = ${dim_salesforce_user.user_email} ;;
  }
  join: dim_salesforce_user__task {
    from: dim_salesforce_user
    view_label: "Vitally Task Assignee"
    type: left_outer
    relationship: many_to_one
    sql_on: ${vitally_tasks_api.task_assignee_email} = ${dim_salesforce_user__task.user_email} ;;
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
    type: left_outer
    relationship: many_to_one
    sql_on: ${vitally_tasks_api.task_assignee_email} = ${dim_salesforce_user.user_email} ;;
  }
  join: rpt_vitally_task_activity_rolling_30days {
    view_label: "Vitally Task Activity (Rolling 30d)"
    type: left_outer
    relationship: one_to_many
    sql_on: ${vitally_tasks_api.task_id} = ${rpt_vitally_task_activity_rolling_30days.task_id} ;;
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
    view_label: "Vitally Note Assignee"
    type: left_outer
    relationship: many_to_one
    sql_on: ${vitally_notes_api.note_assignee_email} = ${dim_salesforce_user.user_email} ;;
  }
}

explore: rpt_net_revenue_retention_agg {
  label: "Net Revenue Retention (TESTING)"
  view_label: "Net Revenue Retention"
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_net_revenue_retention_agg.organization_id} = ${dim_organization.id} ;;
  }
}

explore: gainsight_call_to_action {
  label: "CS GS All Call to Action (Testing)"
  view_label: "Call to Action"
  join: dim_organization {
    view_label: "Call to Action Organization"
    type: left_outer
    relationship: one_to_many
    sql_on: ${gainsight_call_to_action.company_id} = ${dim_organization.gs_company_id} ;;
  }
  join: dim_salesforce_user_cta {
    from: dim_salesforce_user
    view_label: "Call to Action Owner"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gainsight_call_to_action.owner_id} = ${dim_salesforce_user_cta.gs_user_id} ;;
  }
  join: gainsight_task {
    view_label: "Task"
    type: left_outer
    relationship: one_to_many
    sql_on: ${gainsight_call_to_action.cta_id} = ${gainsight_task.cta_id} ;;
  }
}

explore: gainsight_success_plan {
  label: "CS GS Integration (Testing)"
  view_label: "Success Plan"
  join: dim_salesforce_user {
    view_label: "Success Plan Owner"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gainsight_success_plan.owner_id} = ${dim_salesforce_user.gs_user_id} ;;
  }
  join: dim_organization {
    view_label: "Success Plan Organization"
    type: left_outer
    relationship: one_to_many
    sql_on: ${gainsight_success_plan.company_id} = ${dim_organization.gs_company_id} ;;
  }
  join: gainsight_call_to_action {
    view_label: "Call to Action"
    type: left_outer
    relationship: one_to_many
    sql_on: ${gainsight_success_plan.success_plan_id} = ${gainsight_call_to_action.success_plan_id} ;;
    }
  join: dim_salesforce_user_cta {
    from: dim_salesforce_user
    view_label: "Call to Action Owner"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gainsight_call_to_action.owner_id} = ${dim_salesforce_user_cta.gs_user_id} ;;
  }
  join: gainsight_task {
    view_label: "Task"
    type: left_outer
    relationship: one_to_many
    sql_on: ${gainsight_call_to_action.cta_id} = ${gainsight_task.cta_id} ;;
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
}

explore: fact_ops_workbench_tasks {
  label: "Ops Workbench Tasks"
  view_label: "Ops Workbench Tasks"
}

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}
named_value_format: currency_value_format_2dec {
    value_format: "$0"
  # strict_value_format: yes
}

connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_success/*.view.lkml"
include: "../views/dbt_success/*/*.view.lkml"
include: "../views/dbt_product/integrations/*/*.view.lkml"

################
#---EXPLORES---#
################

explore: churn_and_retention {
  view_label: "Churn Metrics Monthly"
  join: churn_and_retention_quarterly {
    view_label: "Churn Metrics Quarterly (AVG) (WIP)"
    type: left_outer
    relationship: many_to_one
    sql_on: ${churn_and_retention.organization_id} = ${churn_and_retention_quarterly.organization_id}
              and ${churn_and_retention.contract_id} = ${churn_and_retention_quarterly.contract_id}
              and ${churn_and_retention.analysed_month_quarter} = ${churn_and_retention_quarterly.analysed_quarter_quarter};;
  }
  join: churn_and_retention_quarterly_aggregate {
    view_label: "Churn Metrics Quarterly (Aggregate) (WIP)"
    type: left_outer
    relationship: many_to_one
    sql_on: ${churn_and_retention.organization_id} = ${churn_and_retention_quarterly_aggregate.organization_id}
              and ${churn_and_retention.contract_id} = ${churn_and_retention_quarterly_aggregate.contract_id}
              and ${churn_and_retention.analysed_month_quarter} = ${churn_and_retention_quarterly_aggregate.analysed_quarter_quarter};;
  }
  join: churn_and_retention_yearly {
    view_label: "Churn Metrics Yearly (AVG) (WIP)"
    type: left_outer
    relationship: many_to_one
    sql_on: ${churn_and_retention.organization_id} = ${churn_and_retention_yearly.organization_id}
              and ${churn_and_retention.contract_id} = ${churn_and_retention_yearly.contract_id}
              and ${churn_and_retention.analysed_month_year} = ${churn_and_retention_yearly.analysed_year_year};;}
  join: churn_and_retention_yearly_aggregate {
    view_label: "Churn Metrics Yearly (Aggregate) (WIP)"
    type: left_outer
    relationship: many_to_one
    sql_on: ${churn_and_retention.organization_id} = ${churn_and_retention_yearly_aggregate.organization_id}
              and ${churn_and_retention.contract_id} = ${churn_and_retention_yearly_aggregate.contract_id}
              and ${churn_and_retention.analysed_month_year} = ${churn_and_retention_yearly_aggregate.analysed_year_year};;}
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

explore: time_to_reply {
  join: salesforce_users {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${time_to_reply.email_address_clean} = ${salesforce_users.user_email} ;;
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

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}
named_value_format: currency_value_format_2dec {
    value_format: "$0"
  # strict_value_format: yes
}

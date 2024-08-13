connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt_simplesat/*/*.view.lkml"

# Specific includes, order alphabetically
include: "../views/dbt_admin/dim_deel_org_chart_relationships.view.lkml"
include: "../views/dbt_postgres_rds/dim_profile.view.lkml"
include: "../views/dbt_postgres_rds/dim_organization.view.lkml"
include: "../views/dbt_sales/customer_success_manager.view.lkml"
include: "../views/dbt_contracts/*/dim_contracts.view.lkml"
include: "../views/dbt_jira/*/fact_jira_issues.view.lkml"
include: "../views/dbt_jira/*/+fact_jira_issues.view.lkml"
include: "../views/dbt_zendesk/base/tickets.view.lkml"
include: "../views/dbt_zendesk/refined/+tickets.view.lkml"

################
#---EXPLORES---#
################

explore: simplesat_hrx_nps_surveys {
  label: "NPS Surveys"
  view_label: "» NPS Surveys"
  description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/dbt_simplesat/explore_hrx_nps_surveys.md"
  from: simplesat_hrx_nps_surveys
  join:  dim_profile {
    view_label: "Profile"
    type: left_outer
    sql_on: ${simplesat_hrx_nps_surveys.profile_id} = ${dim_profile.profile_id} ;;
    relationship: many_to_one
  }

  join: tickets {
    view_label: "Zendesk Tickets"
    from: tickets
    type: left_outer
    sql_on: ${tickets.requester_id} = ${simplesat_hrx_nps_surveys.zd_user_id} ;;
    relationship: many_to_one
    fields: [tickets.ticket_link, tickets.created_date, tickets.via_channel, tickets.custom_root_cause_support, tickets.domain, tickets.domain_product_team, tickets.count, tickets.HRX_daily_tasks, tickets.side_escalated_tickets, tickets.recipient, tickets.subject]
  }

  join: organization {
    from: dim_organization
    type: left_outer
    sql_on: ${simplesat_hrx_nps_surveys.organization_id} = ${organization.id} ;;
    relationship: many_to_one
  }

  join: customer_success_manager   {
    view_label: "Organization"
    from: customer_success_manager
    type: left_outer
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
    relationship: many_to_one
    fields: [customer_success_manager.csm_region]
  }

 join: fact_contracts {
   from:  dim_contracts
   type: left_outer
   relationship: many_to_one
   sql_on: ${simplesat_hrx_nps_surveys.contract_id} = ${fact_contracts.contract_id} ;;
 }

  join: account_owner_direct_manager {
    from:  dim_deel_org_chart_relationships
    view_label: "Organization"
    type: left_outer
    relationship: many_to_many
    sql_on:  ${account_owner_direct_manager.child_profile_work_email} = ${organization.account_owner_email};;
    fields: [custom_label_manager_email, custom_label_manager_name]
  }

  join: fact_jira_issues {
    view_label: "Jira Issues Details"
    type: left_outer
    sql_on: ${simplesat_hrx_nps_surveys.issue_key} = ${fact_jira_issues.issue_key} ;;
    relationship: one_to_one
    fields: [fact_jira_issues.issues_view_pure_set*]
  }

}

# VALUE FORMATS

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

named_value_format: negative_currency_value_format {
  value_format: "[<=1000000]$0.00,,\"M\";[<=1000]$0,\"K\";$0"
}

named_value_format: million_thousand_value_format {
  value_format: "[>=1000000]0.00,,\"M\";[>=1000]0,\"K\";0"
}

named_value_format: negative_million_thousand_value_format {
  value_format: "[<=1000000]0.00,,\"M\";[<=1000]0,\"K\";0"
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

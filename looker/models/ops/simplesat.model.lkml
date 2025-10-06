connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/ops/simplesat/*/*.view.lkml"

# Specific other schemas includes, order alphabetically
include: "/looker/views/data/*/*dim_deel_org_chart_relationships.view.lkml"

include: "/looker/views/core/*/*dim_contracts.view.lkml"

include: "/looker/views/ops/jira/*/*fact_jira_issues.view.lkml"

include: "/looker/views/core/*/*dim_profile.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"

include: "/looker/views/ops/zendesk/*/*tickets.view.lkml"
include: "/looker/views/ops/zendesk/*/*groups.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/salesforce_users.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/salesforce_accounts.view.lkml"




################
#---EXPLORES---#
################

explore: simplesat_hrx_nps_surveys {
  label: "NPS Surveys"
  view_label: "» NPS Surveys"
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
    fields: [tickets.ticket_link, tickets.created_date, tickets.via_channel, tickets.zd_rc_0, tickets.zd_rc_0_domain, tickets.zd_rc_0_product_team, tickets.count, tickets.HRX_daily_tasks, tickets.side_escalated_tickets, tickets.recipient, tickets.subject]
  }

  join: groups {
    view_label: "Zendesk Groups"
    from: groups
    type: left_outer
    sql_on: ${tickets.group_id} = ${groups.id} ;;
    relationship: many_to_one
    fields: [groups.name]
  }

  join: organization {
    from: dim_organization
    type: left_outer
    sql_on: ${simplesat_hrx_nps_surveys.organization_id} = ${organization.id} ;;
    relationship: many_to_one
  }

  join: salesforce_accounts {
    relationship: one_to_one
    fields: [is_opted_out_of_client_testimonial]
    sql_on: ${organization.account_id} = ${salesforce_accounts.account_id} ;;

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

  join: customer_success_manager {
    from: salesforce_users
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
    relationship: many_to_one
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

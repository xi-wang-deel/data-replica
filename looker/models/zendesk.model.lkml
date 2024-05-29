connection: "snowflake_analytics"


# Standard includes
include: "../views/dbt_zendesk/*/*.view.lkml"

# Specific includes, order alphabetically
include: "../views/dbt/dim_country.view.lkml"
include: "../views/dbt_admin/dim_deel_org_chart_relationships.view.lkml"
include: "../views/dbt_eor/dim_core_ops_country_owner.view.lkml"
include: "../views/dbt_postgres_rds/dim_organization.view.lkml"
include: "../views/dbt_postgres_rds/dim_profile.view.lkml"
include: "../views/dbt_sales/customer_success_manager.view.lkml"

include: "../views/dbt_jira/*/fact_jira_issues.view.lkml"
include: "../views/dbt_jira/*/+fact_jira_issues.view.lkml"
include: "../views/dbt_jira/*/fact_jira_slas.view.lkml"
include: "../views/dbt_jira/*/+fact_jira_slas.view.lkml"

include: "../views/dbt_product/*.view.lkml"


################
#---EXPLORES---#
################

#explore: chatbot_deflection {}

explore: zendesk_support_deel__country_tickets {
  label: "Benefits Ticket Rate by Month and Country"
  description: "This Explore is for Benefits Zendesk Ticket Rate aggregated by Month and Employee Country (based on Zendesk employee country field)"

  join: tickets {
    from: tickets
    view_label: "Tickets Details"
    type: left_outer
    sql_on:
      ${zendesk_support_deel__country_tickets.month_date} = ${tickets.created_date}
      and ${zendesk_support_deel__country_tickets.zendesk_employee_country} = ${zendesk_support_deel__country_tickets.zendesk_employee_country};;
    relationship: one_to_many
    fields: [tickets.tickets_view_pure_set*]
  }
}

explore: zendesk_support_deel__daily_activity {
  label: "Daily Activity"
  view_label: "» Zendesk Daily Activity"
  join: tickets {
    view_label: "Tickets Details"
    from: tickets
    type: left_outer
    sql_on: ${zendesk_support_deel__daily_activity.ticket_id} = ${tickets.id} ;;
    relationship: many_to_one
    fields: [tickets.tickets_view_pure_set*]
}

  join: employee_country {
    view_label: "Dim OPS SD Country"
    from: dim_country
    type: left_outer
    sql_on: ${tickets.standardised_custom_employee_country} = ${employee_country.country} ;;
    relationship: many_to_one
  }

  join: users {
    view_label: ""
    from: users
    type: left_outer
    sql_on: ${users.id} = ${zendesk_support_deel__daily_activity.assigned_agent_id} ;;
    relationship: many_to_one
    fields: [users.email]
  }

  join: dim_deel_org_chart_relationships {
    view_label: "» Zendesk Daily Activity"
    from: dim_deel_org_chart_relationships
    type: left_outer
    sql_on: ${users.email} = ${dim_deel_org_chart_relationships.child_profile_work_email} ;;
    relationship: many_to_one
    fields: [dim_deel_org_chart_relationships.view_pure_set*]
  }

}

# explore: agent_handling_time {
#   label: "Agent Handling Time"
#   view_label: "» Agent Handling Time"
#   description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/dbt_zendesk/explore_agent_handling.md"
#   tags: ["Relevant Explore", "Zendesk"]

#   join: tickets {
#     from: tickets
#     view_label: "Tickets Details"
#     type: left_outer
#     sql_on:${agent_handling_time.ticket_id} = ${tickets.id};;
#     relationship: one_to_many
#     fields: [tickets.tickets_view_pure_set*]
#   }

#   join: agent {
#     from: users
#     view_label: "Agent Details"
#     type: left_outer
#     sql_on:${agent_handling_time.agent_id} = ${agent.id};;
#     relationship: one_to_many
#     fields: [agent.name,agent.support_team, agent.pod_affiliation, agent.user_age]
#   }
# }

explore: zendesk_support_deel__events_history {
  label: "Events History"
  view_label: "» Events History"
  description: ""

  join: tickets {
    from: tickets
    view_label: "Tickets Details"
    type: left_outer
    sql_on:${zendesk_support_deel__events_history.ticket_id} = ${tickets.id};;
    relationship: many_to_one
    fields: [tickets.tickets_view_pure_set*]
  }

  join: agent {
    from: users
    view_label: "Agent Details"
    type: left_outer
    sql_on:${zendesk_support_deel__events_history.event_assigned_agent_id} = ${agent.id};;
    relationship: many_to_one
    fields: [agent.name,agent.support_team, agent.pod_affiliation, agent.user_age, agent.agent_cohort_starting_flag_date, agent.agent_cohort_starting_flag_week]
  }
}

explore: tickets {
  view_label: "» Tickets"
  persist_for: "3 hours"
  sql_always_where: ${is_deleted} = FALSE;;
  #extension: required

  # join: tickets_comment {
  #   type: left_outer
  #   sql_on: ${tickets.id} = ${tickets_comment.ticket_id} ;;
  #   relationship: one_to_many
  # }

  join: zendesk_support_deel__events_history {
    view_label: "Events History (Handlings)"
    type: left_outer
    sql_on: ${tickets.id} = ${zendesk_support_deel__events_history.ticket_id}
            and ${zendesk_support_deel__events_history.event_category} = 'handling';;
    relationship: one_to_many
  }
  join: tickets_field_history {
    type: left_outer
    sql_on: ${tickets.id} = ${tickets_field_history.ticket_id} ;;
    relationship: one_to_many
  }
  # join: tickets_tag {
  # type: left_outer
  # sql_on: ${tickets.id} = ${tickets_tag.ticket_id} ;;
  # relationship: many_to_many
  # }

  join: assignee {
    from: users
    relationship: many_to_one
    sql_on: ${tickets.assignee_id} = ${assignee.id} ;;
  }

  join: requester {
    from: users
    relationship: many_to_one
    sql_on: ${tickets.requester_id} = ${requester.id} ;;
  }

  # join: tickets_commenter {
  #   view_label: "Tickets Comment"
  #   from: users
  #   relationship: many_to_one
  #   sql_on: ${tickets_commenter.id} = ${tickets_comment.user_id} ;;
  #   fields: [tickets_commenter.email,tickets_commenter.is_agent, tickets_commenter.name, tickets_commenter.profile_type]
  # }

  join: tickets_history_fact {
    relationship: one_to_one
    sql_on: ${tickets_history_fact.ticket_id} = ${tickets.id} ;;
  }

  join: organizations {
    type: left_outer
    sql_on: ${tickets.organization_id} = ${organizations.id} ;;
    relationship: many_to_one
  }

  join: groups {
    type: left_outer
    sql_on: ${tickets.group_id} = ${groups.id} ;;
    relationship: many_to_one
  }

  join: satisfaction_rating {
   view_label: "CSAT - Satisfaction Rating"
    type: left_outer
    sql_on: ${satisfaction_rating.ticket_id} = ${tickets.id} ;;
    relationship: one_to_one
  }

  join: organization {
    from: dim_organization
    view_label: "Requester Organization Admin Details"
    type: left_outer
    sql_on: coalesce(${requester.profile_organization_id}, ${tickets.ticket_linked_organization_id}) = ${organization.id} ;;
    relationship: one_to_one
  }

  join: customer_success_manager {
    from: customer_success_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

  join: enduser_profile {
    from: dim_profile
    view_label: "Requester Profile Admin Details"
    type: left_outer
    sql_on: ${requester.email} = ${enduser_profile.email} ;;
    relationship: one_to_one
  }

  join: zendesk_support_deel__tickets_support_rate {
    from: zendesk_support_deel__tickets_support_rate
    view_label: "Support Ticket Rate"
    type: left_outer
    sql_on: ${zendesk_support_deel__tickets_support_rate.ticket_id} = ${tickets.id} ;;
    relationship: one_to_one
  }

  join: tickets_status_duration {
    from: tickets_status_duration
    view_label: "Statuses duration"
    type: left_outer
    sql_on: ${tickets_status_duration.ticket_id} = ${tickets.id};;
    relationship: one_to_one
  }

  # join: agent_handling_time {
  #   from: agent_handling_time
  #   view_label: "Agent Handling Time"
  #   type: left_outer
  #   sql_on: ${agent_handling_time.ticket_id} = ${tickets.id};;
  #   relationship: one_to_many
  # }

  join: agent {
    from: users
    view_label: "Event Agent"
    type: left_outer
    sql_on:${zendesk_support_deel__events_history.event_assigned_agent_id} = ${agent.id};;
    relationship: one_to_many
    fields: [agent.name,agent.support_team, agent.pod_affiliation, agent.user_age]
  }

  join: zd_jira_links {
    view_label: "Ι Linked Jira Tickets"
    type: left_outer
    sql_on: ${zd_jira_links.ticket_id} = ${tickets.id} ;;
    relationship: one_to_many
  }

  join: fact_jira_issues {
    view_label: "Ι Jira Issues"
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${zd_jira_links.jira_issue_id} ;;
    relationship: many_to_one
  }

 join: jira_slas {
   from: fact_jira_slas
   view_label: "Ι Jira SLAs"
   type: left_outer
   sql_on: ${fact_jira_issues.id} = ${jira_slas.issue_id} ;;
   relationship: one_to_many
 }

  join: employee_country {
    view_label: "Dim OPS SD Country"
    from: dim_country
    type: left_outer
    sql_on: ${tickets.standardised_custom_employee_country} = ${employee_country.country} ;;
    relationship: many_to_one
  }

  join: core_ops_country_owner {
    from: dim_core_ops_country_owner
    type: left_outer
    sql_on: ${core_ops_country_owner.country}::text = ${tickets.standardised_custom_employee_country} ;;
    relationship: one_to_many
  }

  join: voice_calls_metrics {
    from: voice_calls_metrics
    type: left_outer
    sql_on: ${voice_calls_metrics.ticket_id} = ${tickets.id} ;;
    relationship: one_to_many
  }

  join: keywords {
    from: keywords
    view_label: "NLP Keywords"
    type: left_outer
    sql_on: ${keywords.ticket_id} = ${tickets.id} ;;
    relationship: one_to_one
  }

  join: rca_groups {
    from: rca_groups
    view_label: "Clustering for Auto RCA"
    type: left_outer
    sql_on: ${rca_groups.ticket_id} = ${tickets.id} ;;
    relationship: one_to_one
  }

  join: destination_country {
    from: dim_country
    view_label: "Destination Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${tickets.custom_destination_country} = ${destination_country.zendesk_destination_country} ;;
  }

  join: beehive_metrics {
    from: zendesk_support_deel__project_beehive_metrics
    view_label: "Ι ZD Beehive - Do Not Use"
    type: left_outer
    relationship: one_to_one
    sql_on: ${tickets.id} = ${beehive_metrics.l1_root_ticket} ;;
  }

  join: fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${organizations.id} = ${fact_admin_tags.organization_id}  ;;
  }


}

# VALUE FORMATS

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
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

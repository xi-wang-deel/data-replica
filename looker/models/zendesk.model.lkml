connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_admin/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
include: "../views/dbt_eor/*.view.lkml"
# Specific includes, order alphabetically
#include: "../views/dbt_zendesk/tickets.explore"
include: "../views/dbt_alerting_system/*.view.lkml"
include: "../views/dbt_zendesk/chat_loads/*.view.lkml"
include: "../views/dbt_zendesk/cohere/*.view.lkml"
include: "../views/dbt_aml/*.view.lkml"
include: "../views/dbt_jira/*/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_zendesk/*/*.view.lkml"
include: "../views/dbt_zendesk/playvox/*.view.lkml"
include: "../views/dbt_playvox/*/*.view.lkml"

################
#---EXPLORES---#
################

explore: daily_alerts {}
explore: zd_chatloads_per_active {
  label: "Chatloads per Active"
}
explore: help_support_fast_lane {}
explore: zendesk_issue_reporting {
  label: "Issue Reporting"
}
explore: chatbot_deflection {}
explore: zendesk_support_deel__country_tickets {
  label: "Benefits Chatload by Month and Country"
  description: "This Explore is for Benefits Zendesk Chatload aggregated by Month and Employee Country (based on Zendesk employee country field)"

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

explore: zendesk_agg_daily_backlog {
  label: "Daily Backlog"
  join: tickets {
    view_label: "Tickets Details"
    from: tickets
    type: left_outer
    sql_on: ${zendesk_agg_daily_backlog.ticket_id} = ${tickets.id} ;;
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
    sql_on: ${users.id} = ${zendesk_agg_daily_backlog.assigned_agent_id} ;;
    relationship: many_to_one
    fields: [users.email]
  }

  join: dim_deel_org_chart_relationships {
    view_label: "Zendesk Aggregated Daily Backlog"
    from: dim_deel_org_chart_relationships
    type: left_outer
    sql_on: ${users.email} = ${dim_deel_org_chart_relationships.child_profile_work_email} ;;
    relationship: many_to_one
    fields: [dim_deel_org_chart_relationships.ops_view_pure_set*]
  }

}

explore: agent_handling_time {
  label: "Agent Handling Time"
  view_label: "» Agent Handling Time"
  description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/dbt_zendesk/explore_agent_handling.md"

  join: tickets {
    from: tickets
    view_label: "Tickets Details"
    type: left_outer
    sql_on:${agent_handling_time.ticket_id} = ${tickets.id};;
    relationship: one_to_many
    fields: [tickets.tickets_view_pure_set*]
  }

  join: agent {
    from: users
    view_label: "Agent Details"
    type: left_outer
    sql_on:${agent_handling_time.agent_id} = ${agent.id};;
    relationship: one_to_many
    fields: [agent.name,agent.support_team, agent.pod_affiliation, agent.user_age]
  }

}

explore: tickets {
  view_label: "» Tickets"
  persist_for: "3 hours"
  sql_always_where: ${is_deleted} = FALSE;;
  #extension: required

  join: tickets_comment {
    type: left_outer
    sql_on: ${tickets.id} = ${tickets_comment.ticket_id} ;;
    relationship: one_to_many
  }

  join: tickets_field_history {
    type: left_outer
    sql_on: ${tickets.id} = ${tickets_field_history.ticket_id} ;;
    relationship: one_to_many
  }

 join: tickets_tag {
   type: left_outer
   sql_on: ${tickets.id} = ${tickets_tag.ticket_id} ;;
   relationship: many_to_many
 }

  join: tickets_close_dates {
    type: left_outer
    sql_on: ${tickets.id} = ${tickets_close_dates.ticket_id} ;;
    relationship: one_to_one
  }

  join: assignee {
    from: users
    relationship: many_to_one
    sql_on: ${tickets.assignee_id} = ${assignee.id} ;;
  }

 #join: dim_deel_org_chart_relationships {
 #  view_label: "Assignee"
 #  from: dim_deel_org_chart_relationships
 #  type: left_outer
 #  sql_on: ${assignee.email} = ${dim_deel_org_chart_relationships.child_profile_work_email} ;;
 #  relationship: many_to_one
 #  fields: [dim_deel_org_chart_relationships.ops_view_pure_set*]
 #}

  join: requester {
    from: users
    relationship: many_to_one
    sql_on: ${tickets.requester_id} = ${requester.id} ;;
  }

  join: tickets_commenter {
    from: users
    relationship: many_to_one
    sql_on: ${tickets_commenter.id} = ${tickets_comment.user_id} ;;
  }

  join: tickets_history_fact {
    relationship: one_to_one
    sql_on: ${tickets_history_fact.ticket_id} = ${tickets.id} ;;
  }

  join: organizations {
    type: left_outer
    sql_on: ${tickets.organization_id} = ${organizations.id} ;;
    relationship: many_to_one
  }

  join: organizations_member {
    type: left_outer
    sql_on: ${organizations.id} = ${organizations_member.organization_id} ;;
    relationship: one_to_many
  }

  join: groups {
    type: left_outer
    sql_on: ${tickets.group_id} = ${groups.id} ;;
    relationship: many_to_one
  }

  join: groups_members {
    from: groups_members
    type: left_outer
    sql_on: ${groups_members.user_id} = ${assignee.id} ;;
    relationship: many_to_many
  }

  join: tickets_rating {
    type: left_outer
    sql_on: ${tickets_rating.ticket_id} = ${tickets.id} ;;
    relationship: one_to_one
  }

  join: organization {
    from: dim_organization
    view_label: "Requester Organization Postgres DB Details"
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
    view_label: "Requester Profile Postgres DB Details"
    type: left_outer
    sql_on: ${requester.email} = ${enduser_profile.email} ;;
    relationship: one_to_one
  }

  join: zd_chatloads_per_active {
    from: zd_chatloads_per_active
    view_label: "Support Ticket Rate"
    type: left_outer
    sql_on: ${zd_chatloads_per_active.ticket_id} = ${tickets.id} ;;
    relationship: one_to_one
  }

  join: tickets_escalations_to_emp_exp {
    from: tickets_escalations
    view_label: "Escalations to EX team"
    type: left_outer
    sql_on: ${tickets.id} = ${tickets_escalations_to_emp_exp.ticket_id} ;;
    relationship: one_to_one
  }

  join: tickets_status_duration {
    from: tickets_status_duration
    view_label: "Statuses duration"
    type: left_outer
    sql_on: ${tickets_status_duration.ticket_id} = ${tickets.id};;
    relationship: one_to_one
  }

  join: agent_handling_time {
    from: agent_handling_time
    view_label: "Agent Handling Time"
    type: left_outer
    sql_on: ${agent_handling_time.ticket_id} = ${tickets.id};;
    relationship: one_to_many
  }

  join: agent {
    from: users
    view_label: "Agent Handling Time"
    type: left_outer
    sql_on:${agent_handling_time.agent_id} = ${agent.id};;
    relationship: one_to_many
    fields: [agent.name,agent.support_team, agent.pod_affiliation, agent.user_age]
  }

  join: zd_jira_links {
    view_label: "ΙLinked Jira Tickets"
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

 #join: playvox_deel__evaluations {
 #  from: playvox_deel__evaluations
 # view_label: "Playvox"
 #  type: left_outer
 #  sql_on: ${playvox_deel__evaluations.zendesk_ticket_id} = ${tickets.id} ;;
 #  relationship: one_to_one
 #}
 #
 #join: playvox_deel__sections {
 #  from: playvox_deel__sections
 #  view_label: "Playvox"
 #  type: left_outer
 #  sql_on: ${playvox_deel__sections.evaluation_id} = ${playvox_deel__evaluations.evaluation_id}
 #  and ${playvox_deel__sections.scorecard_id} = ${playvox_deel__evaluations.scorecard_id};;
 #  relationship: one_to_one
 #}
 #
 #join: playvox_deel__questions {
 #  from: playvox_deel__questions
 #  view_label: "Playvox"
 #  type: left_outer
 #  sql_on: ${playvox_deel__questions.evaluation_id} = ${playvox_deel__sections.evaluation_id}
 #        and ${playvox_deel__questions.scorecard_id} = ${playvox_deel__sections.scorecard_id}
 #        and ${playvox_deel__questions.section_id} = ${playvox_deel__sections.section_id} ;;
 #  relationship: one_to_one
 #}

join: evaluations {
  from: evaluations
  view_label: "Playvox"
  type: left_outer
  sql_on: ${evaluations.zendesk_ticket_id} = ${tickets.id} ;;
  relationship: one_to_one
}

join: sections {
  from: sections
  view_label: "Playvox"
  type: left_outer
  sql_on: ${sections.evaluation_id} = ${evaluations.evaluation_id}
    and ${sections.scorecard_id} = ${evaluations.scorecard_id};;
  relationship: one_to_many
}

join: questions {
  from: questions
  view_label: "Playvox"
  type: left_outer
  sql_on: ${questions.evaluation_id} = ${sections.evaluation_id}
          and ${questions.scorecard_id} = ${sections.scorecard_id}
          and ${questions.section_id} = ${sections.section_id} ;;
  relationship: one_to_many
}

join: feedbacks {
  from: feedbacks
  view_label: "Playvox"
  type: left_outer
  sql_on: ${feedbacks.evaluation_id} = ${questions.evaluation_id}
    and ${feedbacks.answer_id} = ${questions.answer_id} ;;
  relationship: one_to_many
}

  join: tickets_norah_history_fact{
    relationship: one_to_one
    sql_on: ${tickets_norah_history_fact.ticket_id} = ${tickets.id} ;;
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

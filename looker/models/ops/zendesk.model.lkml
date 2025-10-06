connection: "snowflake_analytics"


# Source schema includes

include: "/looker/views/ops/zendesk/*/*.view.lkml"

# Specific other schemas includes, order alphabetically
include: "/looker/views/core/utilities/*/*dim_country.view.lkml"
include: "/looker/views/core/*/*dim_contracts.view.lkml"

include: "/looker/views/data/base/dim_deel_org_chart_relationships.view.lkml"

include: "/looker/views/contracts/eor/countries/*/*dim_core_ops_country_owner.view.lkml"

include: "/looker/views/ops/jira/*/*fact_jira_issues.view.lkml"
include: "/looker/views/ops/jira/*/*fact_jira_slas.view.lkml"

include: "/looker/views/core/*/*dim_legal_entity.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/*/*dim_profile.view.lkml"

include: "/looker/views/deel_growth/salesforce/*/salesforce_users.view.lkml"

include: "/looker/views/success/base/gainsight_call_to_action.view.lkml"
include: "/looker/views/ops/people/*/*fact_ops_deelers_daily.view.lkml"


################
#---EXPLORES---#
################

#explore: chatbot_deflection {}

#explore: zendesk_support_deel__country_tickets {
#  label: "Benefits Ticket Rate by Month and Country"
#  description: "This Explore is for Benefits Zendesk Ticket Rate aggregated by Month and Employee Country (based on Zendesk employee country field)"
#
#  join: tickets {
#    from: tickets
#    view_label: "Tickets Details"
#    type: left_outer
#    sql_on:
#      ${zendesk_support_deel__country_tickets.month_date} = ${tickets.created_date}
#      and ${zendesk_support_deel__country_tickets.zendesk_employee_country} = ${zendesk_support_deel__country_tickets.zendesk_employee_country};;
#    relationship: one_to_many
#    fields: [tickets.tickets_view_pure_set*]
#  }
#}

explore: zendesk_support_deel__daily_activity {
  label: "Daily Activity"
  view_label: "1- Zendesk Daily Activity"
  join: tickets {
    view_label: "2- Tickets Details"
    from: tickets
    type: left_outer
    sql_on: ${zendesk_support_deel__daily_activity.ticket_id} = ${tickets.id} ;;
    relationship: many_to_one
    fields: [tickets.tickets_view_pure_set*]
}

  join: employee_country {
    view_label: "3- Dim OPS SD Country"
    from: dim_country
    type: left_outer
    sql_on: ${tickets.standardised_custom_employee_country} = ${employee_country.country} ;;
    relationship: many_to_one
  }

  join: users {
    view_label: "1- Zendesk Daily Activity"
    from: users
    type: left_outer
    sql_on: ${users.id} = ${zendesk_support_deel__daily_activity.assigned_agent_id} ;;
    relationship: many_to_one
    fields: [users.email, users.agent_department, users.agent_direct_manager_email]
  }

 #join: dim_deel_org_chart_relationships {
 #  view_label: "1- Zendesk Daily Activity"
 #  from: dim_deel_org_chart_relationships
 #  type: left_outer
 #  sql_on: ${users.email} = ${dim_deel_org_chart_relationships.child_profile_work_email} ;;
 #  relationship: many_to_one
 #  fields: [dim_deel_org_chart_relationships.view_pure_set*]
 #}

  join: dim_legal_entity {
    from: dim_legal_entity
    view_label: "3- Dim Legal Entity"
    type: left_outer
    sql_on: ${tickets.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
    relationship: one_to_one
    fields: [dim_legal_entity.has_embedded_managed_experience_enabled ]
  }

}

explore: zendesk_support_deel__events_history_event {
  from: zendesk_support_deel__events_history
  label: "Events History"
  view_label: "» Events History"
  description: ""

  join: tickets {
    from: tickets
    view_label: "Tickets Details"
    type: left_outer
    sql_on:${zendesk_support_deel__events_history_event.ticket_id} = ${tickets.id};;
    relationship: many_to_one
    fields: [tickets.tickets_view_pure_set*]
  }

  join: agent {
    from: users
    view_label: "Agent Details"
    type: left_outer
    sql_on:${zendesk_support_deel__events_history_event.event_assigned_agent_id} = ${agent.id};;
    relationship: many_to_one
    fields: [agent.name, agent.email, agent.support_team, agent.pod_affiliation, agent.user_age, agent.agent_cohort_starting_flag_date, agent.agent_cohort_starting_flag_week]
  }
}

explore: zendesk_support_deel__agent_tickets_daily_activity {
  label: "Zendesk Agent Daily Activity"
  view_label: "» Zendesk Agent Daily Activity"
  description: ""

  join: tickets {
    view_label: "Ticket Filters"
    type: left_outer
    sql_on:${zendesk_support_deel__agent_tickets_daily_activity.ticket_id} = ${tickets.id};;
    relationship: many_to_one
    fields: [tickets.via_channel, tickets.via_channel_category, tickets.pod_name, tickets.zd_rc_0, tickets.zd_rc_0_product_team, tickets.zd_rc_0_domain, tickets.deel_organization_id, tickets.tags]
  }

  join: agent {
    from: users
    view_label: "Agent Current Details"
    type: left_outer
    sql_on:${zendesk_support_deel__agent_tickets_daily_activity.agent_user_id} = ${agent.id};;
    relationship: many_to_one
    fields: [agent.name,agent.email,agent.support_team, agent.pod_affiliation, agent.user_age, agent.agent_cohort_starting_flag_date, agent.agent_cohort_starting_flag_week, agent.agent_department, agent.agent_direct_manager_email]
  }

  join: fact_ops_deelers_daily {
    view_label: "Agent Historic Details"
    type: left_outer
    sql_on:
      ${zendesk_support_deel__agent_tickets_daily_activity.agent_work_email} = ${fact_ops_deelers_daily.work_email}
      and ${zendesk_support_deel__agent_tickets_daily_activity.reporting_date_date} = ${fact_ops_deelers_daily.base_date} ;;
    relationship: many_to_one
    fields: [was_hired_this_month, was_terminated_this_month, was_active_first_day_of_month, is_active_end_of_month_or_now, manager_preferred_name, manager_work_email, manager_job_title, manager_simplified_job_title]
  }
}

explore: tickets {
  view_label: "» Tickets"
  persist_for: "3 hours"
  sql_always_where: ${is_deleted} = FALSE;;
  #extension: required
  fields:  [
    ALL_FIELDS*,
    -zendesk_support_deel__events_history_handling.event_category,
    -zendesk_support_deel__events_history_handling.event_starting_name,
    -zendesk_support_deel__events_history_handling.event_ending_name,
    -zendesk_support_deel__events_history_handling.is_cx_volume,
    -zendesk_support_deel__events_history_handling.cx_volume_status,
    -zendesk_support_deel__events_history_handling.is_cx_new_volume,
    -zendesk_support_deel__events_history_handling.is_cx_reopened_volume,
    -zendesk_support_deel__events_history_handling.is_cx_volume_rt_higher_24hs,
    -zendesk_support_deel__events_history_handling.cx_ticket_status,
    -zendesk_support_deel__events_history_handling.count_status_changes,
    -zendesk_support_deel__events_history_handling.count_assignee_changes,
    -zendesk_support_deel__events_history_handling.count_cx_volume,
    -zendesk_support_deel__events_history_handling.count_cx_new_volume,
    -zendesk_support_deel__events_history_handling.count_cx_reopened_volume,
    -zendesk_support_deel__events_history_handling.count_new_tickets_rt_breach_higher_2m,
    -zendesk_support_deel__events_history_handling.count_tickets_breach_rt_threshold,
    -zendesk_support_deel__events_history_handling.pct_tickets_breach_rt_threshold,
    -zendesk_support_deel__events_history_handling.count_new_tickets_rt_breach_higher_8hs,
    -zendesk_support_deel__events_history_handling.count_reopened_tickets_rt_breach_higher_24hs,
    -zendesk_support_deel__events_history_handling.pct_new_tickets_breach_frt_higher_2m,
    -zendesk_support_deel__events_history_handling.pct_new_tickets_breach_frt_higher_8hs,
    -zendesk_support_deel__events_history_handling.count_tickets_breach_rt_threshold,

    -zendesk_support_deel__events_history_status.event_category,
    -zendesk_support_deel__events_history_status.event_starting_name,
    -zendesk_support_deel__events_history_status.event_ending_name,
    -zendesk_support_deel__events_history_status.count_handlings,
    -zendesk_support_deel__events_history_status.count_assignee_changes,

  ]
  join: zendesk_support_deel__events_history_handling {
   from: zendesk_support_deel__events_history
    view_label: "Handling History"
    type: left_outer
    sql_on: ${tickets.id} = ${zendesk_support_deel__events_history_handling.ticket_id}
            and ${zendesk_support_deel__events_history_handling.event_category} = 'handling';;
    relationship: one_to_many
    # fields: [zendesk_support_deel__events_history_handling.all_fields_1*, -zendesk_support_deel__events_history_handling.status_specific_fields*]
  }

  join: zendesk_support_deel__events_history_status {
    from:  zendesk_support_deel__events_history
    view_label: "Status History"
    type: left_outer
    sql_on: ${tickets.id} = ${zendesk_support_deel__events_history_status.ticket_id}
      and ${zendesk_support_deel__events_history_status.event_category} = 'status';;
    relationship: one_to_many
  }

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

  join: tickets_history_fact {
    relationship: one_to_one
    sql_on: ${tickets_history_fact.ticket_id} = ${tickets.id} ;;
  }

 #join: organizations {
 #  type: left_outer
 #  sql_on: ${tickets.organization_id} = ${organizations.id} ;;
 #  relationship: many_to_one
 #}

  join: groups {
    type: left_outer
    sql_on: ${tickets.group_id} = ${groups.id} ;;
    relationship: many_to_one
  }

  join: satisfaction_rating {
   view_label: "1 - CSAT - Satisfaction Rating"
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

  join: enduser_profile {
    from: dim_profile
    view_label: "Requester Profile Admin Details"
    type: left_outer
    sql_on: ${requester.email} = ${enduser_profile.email} ;;
    relationship: one_to_one
  }

  join: dim_legal_entity {
    from: dim_legal_entity
    type: left_outer
    sql_on: ${tickets.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
    relationship: one_to_one
    fields: [dim_legal_entity.has_embedded_managed_experience_enabled ]
  }

  join: customer_success_manager {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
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

  join: agent {
    from: users
    view_label: "Handling History"
    type: left_outer
    sql_on:${zendesk_support_deel__events_history_handling.event_assigned_agent_id} = ${agent.id};;
    relationship: one_to_many
    fields: [agent.name, agent.support_team, agent.pod_affiliation, agent.user_age, agent.agent_cohort_week_date]
  }

  join: agent_dim_status {
    from: users
    view_label: "Status History"
    type: left_outer
    sql_on:${zendesk_support_deel__events_history_status.event_assigned_agent_id} = ${agent_dim_status.id};;
    relationship: one_to_many
    fields: [agent_dim_status.name, agent_dim_status.support_team, agent_dim_status.pod_affiliation, agent_dim_status.user_age, agent_dim_status.agent_cohort_week_date]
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
    sql_on: ${fact_jira_issues.issue_id} = ${zd_jira_links.jira_issue_id} ;;
    relationship: many_to_one
  }

 join: jira_slas {
   from: fact_jira_slas
   view_label: "Ι Jira SLAs"
   type: left_outer
   sql_on: ${fact_jira_issues.issue_id} = ${jira_slas.issue_id} ;;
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

  join: destination_country {
    from: dim_country
    view_label: "Destination Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${tickets.custom_destination_country} = ${destination_country.zendesk_destination_country} ;;
  }

  join: dim_contracts {
    view_label: "Requester Profile Admin Details"
    relationship: many_to_many
    sql_on: ${dim_contracts.worker_profile_id} = ${enduser_profile.profile_id} ;;
    fields: [
      dim_contracts.contract_type_group,
      dim_contracts.contract_type_main,
      dim_contracts.contract_type,
      dim_contracts.is_active_now
    ]
  }

  join: zendesk_support_deel__agent_ai_sat_score {
    view_label: "2 - AI SAT Score"
    relationship: one_to_one
    sql_on: ${tickets.id} = ${zendesk_support_deel__agent_ai_sat_score.ticket_id} ;;
  }

  join: gainsight_call_to_action {
    view_label: "Gainsight CTA"
    relationship: one_to_one
    sql_on: ${tickets.id} = ${gainsight_call_to_action.ticket_id} ;;
  }

  join: zendesk_support_deel__slas {
    view_label: "SLAs"
    relationship: one_to_many
    sql_on: ${tickets.id} = ${zendesk_support_deel__slas.ticket_id} ;;
  }
}

explore: zendesk_support_deel__slas {
  sql_always_where: ${metric_granularity} = 'ticket' ;;
  label: "Zendesk SLAs"
  view_label: "SLA Instances"

  join: tickets {
    view_label: "Ticket"
    relationship: many_to_one
    sql_on: ${tickets.id} = ${zendesk_support_deel__slas.ticket_id} ;;
    fields: [tickets_view_pure_set*]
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

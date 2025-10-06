connection: "snowflake_analytics"


# Source schema includes

include: "/looker/views/ops/ops/*/*.view.lkml"

# Specific other schemas includes, order alphabetically
include: "/looker/views/ops/zendesk/*/*groups.view.lkml"
include: "/looker/views/ops/zendesk/*/*tickets.view.lkml"
include: "/looker/views/ops/zendesk/*/*tickets_history_fact.view.lkml"
include: "/looker/views/ops/zendesk/*/*users.view.lkml"
include: "/looker/views/ops/people/*/*fact_ops_deelers_monthly.view.lkml"
include: "/looker/views/ops/people/*/*fact_ops_deelers_daily.view.lkml"
include: "/looker/views/data/*/*dim_deelers_categorization.view.lkml"

include: "/looker/views/ops/jira/*/*fact_jira_issues.view.lkml"


################
#---EXPLORES---#
################


explore: fact_ops_agent_activity_daily {
  label: "Agent Daily Activity"
  view_label: "» Agent Daily Activity"

  join: users {
    view_label: "Zendesk User"
    sql_on: ${fact_ops_agent_activity_daily.zendesk_user_id} = ${users.id} ;;
    relationship: many_to_one
    fields: [users.active, users.agent_cohort_week_date, users.agent_direct_manager_email, users.agent_direct_manager_name,
      users.is_agent, users.pod_affiliation, users.role, users.profile_type, users.support_agent_name, users.support_team,
      users.standard_timezone, users.user_age]
  }
}

explore: fact_ops_support_cases {
  label: "Ops Support Cases"
  view_label: "a. Ops Support Cases"

  join: root_ticket {
    from: tickets
    view_label: "b. Root Ticket"
    sql_on: ${fact_ops_support_cases.root_ticket_id} = ${root_ticket.id} ;;
    relationship: one_to_one
    fields: [tickets_view_pure_set*]
  }

  join: root_ticket_assignee {
    from: users
    view_label: "b. Root Ticket"
    sql_on: ${root_ticket.assignee_id} = ${root_ticket_assignee.id} ;;
    relationship: many_to_one
    fields: [root_ticket_assignee.email, root_ticket_assignee.agent_direct_manager_email]
  }

  join: root_ticket_requester {
    from: users
    view_label: "b. Root Ticket"
    sql_on: ${root_ticket.requester_id} = ${root_ticket_requester.id} ;;
    relationship: many_to_one
    fields: [root_ticket_requester.email, root_ticket_requester.agent_direct_manager_email]
  }

  join: root_ticket_group {
    from: groups
    view_label: "b. Root Ticket"
    sql_on: ${root_ticket.group_id} = ${root_ticket_group.id} ;;
    relationship: many_to_one
    type: left_outer
  }

  join: final_linked_ticket {
    from: tickets
    view_label: "c. Final Linked  ZD Ticket (if applicable)"
    sql_on: ${fact_ops_support_cases.final_linked_id} = cast(${final_linked_ticket.id} as string)
        and ${fact_ops_support_cases.final_tool} = 'zendesk';;
    relationship: one_to_one
    type: left_outer
    fields: [tickets_view_pure_set*]
  }

  join: final_linked_ticket_group {
    from: groups
    view_label: "c. Final Linked  ZD Ticket (if applicable)"
    sql_on: ${final_linked_ticket.group_id} = ${final_linked_ticket_group.id} ;;
    relationship: many_to_one
    type: left_outer
  }

  join: final_linked_ticket_assignee {
    from: users
    view_label: "c. Final Linked  ZD Ticket (if applicable)"
    sql_on: ${final_linked_ticket.assignee_id} = ${final_linked_ticket_assignee.id} ;;
    relationship: many_to_one
    fields: [final_linked_ticket_assignee.email, final_linked_ticket_assignee.agent_direct_manager_email]
  }

  join: final_linked_ticket_requester {
    from: users
    view_label: "c. Final Linked  ZD Ticket (if applicable)"
    sql_on: ${final_linked_ticket.requester_id} = ${final_linked_ticket_requester.id} ;;
    relationship: many_to_one
    fields: [final_linked_ticket_requester.email, final_linked_ticket_requester.agent_direct_manager_email]
  }

  join: final_linked_jira_issue {
    from: fact_jira_issues
    view_label: "c. Final Linked JIRA Issue (if applicable)"
    sql_on: ${fact_ops_support_cases.final_linked_id} = ${final_linked_jira_issue.issue_key}
      and ${fact_ops_support_cases.final_tool} = 'jira';;
    relationship: one_to_one
    type: left_outer
    fields: [issues_view_pure_set*]
  }

}

explore: fact_ops_workload_tasks {
  label: "Ops Workload Tasks"
  view_label: "» Ops Workload Tasks"

  join: dim_deelers_categorization {
    view_label: "Assignee"
    sql_on: ${fact_ops_workload_tasks.assignee_email} = ${dim_deelers_categorization.work_email} ;;
    relationship: many_to_one
    type: left_outer
    fields: [
      ops_department,
      manager_work_email,
      manager_preferred_name,
      timezone,
      is_worker_active,
      is_manager
    ]
  }
}

explore: fact_support_case_events {
  label: "Support Case Events"
  view_label: "» Events"

  join: fact_ops_support_cases {
    view_label: "Support Cases"
    sql_on: ${fact_support_case_events.root_ticket_id} = ${fact_ops_support_cases.root_ticket_id} ;;
    relationship: many_to_one
    type: left_outer
  }
}

explore: fact_ops_deelers_monthly {
  label: "Ops Monthly Headcount"
  view_label: "» Ops Deelers Monthly"

  join: dim_deelers_categorization {
    view_label: "Deeler"
    sql_on: ${fact_ops_deelers_monthly.worker_id} = ${dim_deelers_categorization.worker_id} ;;
    relationship: many_to_one
    type: left_outer
    fields: [
              slack_user_id,
              hris_profile_id,
              status,
              manager_work_email,
              manager_preferred_name,
              timezone,
              acquired_org,
              region,
              tenure_category,
              count_direct_reports,
              start_date,
              end_date,
              is_worker_active,
              is_manager
            ]
  }
}

explore: fact_ops_deelers_daily {
  label: "Ops Daily Headcount"
  view_label: "» Ops Deelers Daily"

  join: dim_deelers_categorization {
    view_label: "Deeler"
    sql_on: ${fact_ops_deelers_daily.worker_id} = ${dim_deelers_categorization.worker_id} ;;
    relationship: many_to_one
    type: left_outer
    fields: [
      slack_user_id,
      hris_profile_id,
      status,
      manager_work_email,
      manager_preferred_name,
      timezone,
      acquired_org,
      region,
      tenure_category,
      count_direct_reports,
      start_date,
      end_date,
      is_worker_active,
      is_manager,
      is_on_pto_now
    ]
  }
}

explore: fact_ops_p4p_scores {
  view_label: "» P4P Scores"
  label: "P4P Scores"
  join: kpi_scores {
    sql: LEFT JOIN LATERAL FLATTEN(input => fact_ops_p4p_scores.kpi_scores) AS kpi_scores ;;
    relationship: one_to_many
  }
}



# VALUE FORMATS

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

named_value_format: duration_seconds {
  value_format: "0 \" sec\""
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

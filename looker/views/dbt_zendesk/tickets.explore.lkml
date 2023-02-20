# Standard includes
include: "../../views/dbt/*.view.lkml"
include: "../../views/dbt_postgres_rds/*.view.lkml"
include: "../../views/dbt_eor/*.view.lkml"
# Specific includes, order alphabetically
include: "../../views/dbt_aml/*.view.lkml"
include: "../../views/dbt_jira/*.view.lkml"
include: "../../views/dbt_zendesk/*.view.lkml"
include: "../../views/dbt_zendesk/playvox/*.view.lkml"
include: "../../views/dbt_zendesk/chat_loads/*.view.lkml"
include: "users.view.lkml"

explore: tickets {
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

 #join: tickets_tag_history {
 #  type: left_outer
 #  sql_on: ${tickets.id} = ${tickets_tag.ticket_id} ;;
 #  relationship: many_to_many
 #}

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

# join: tickets_first_ever_assignee {
#   type: left_outer
#   relationship: one_to_one
#   sql_on:  ${tickets_first_ever_assignee.ticket_id} = ${tickets.id};;
# }

 #join: tickets_assignee_fact {
 #  type: left_outer
 #  sql_on: ${tickets.assignee_id} = ${tickets_assignee_fact.assignee_id} ;;
 #  relationship: many_to_one
 #}

  join: requester {
    from: users
    relationship: many_to_one
    sql_on: ${tickets.requester_id} = ${requester.id} ;;
  }

 #join: requester_facts {
 #  sql_on:  ${requester.id} = ${requester_facts.id} ;;
 #  relationship: one_to_one
 #}

 #join: requester_previous_tickets {
 #  from: tickets
 #  type: left_outer
 #  sql_on: ${tickets.requester_id} = ${requester_previous_tickets.requester_id} AND
 #        ${tickets.id} != ${requester_previous_tickets.id} AND
 #        ${tickets.created_date} < ${requester_previous_tickets.created_date};;
 #  relationship: one_to_many
 #}

  join: tickets_commenter {
    from: users
    relationship: many_to_one
    sql_on: ${tickets_commenter.id} = ${tickets_comment.user_id} ;;
  }

 join: ticket_comment_response_times {
   relationship: one_to_many
   sql_on: ${tickets_commenter.id} = ${ticket_comment_response_times.responding_agent_id} ;;
 }

  join: tickets_history_fact {
    relationship: one_to_one
    sql_on: ${tickets_history_fact.ticket_id} = ${tickets.id} ;;
  }


# join: tickets_first_time_solved {
#   relationship: one_to_one
#   sql_on: ${tickets_first_time_solved.ticket_id} = ${tickets.id} ;;
# }


  join: organizations {
    type: left_outer
    sql_on: ${tickets.organization_id} = ${organizations.id} ;;
    relationship: many_to_one
  }

  join: dim_organization {
    type: left_outer
    sql_on: ${tickets.organization_id} = ${dim_organization.organization_id};;
    relationship: many_to_one
  }

  join: organizations_member {
    type: left_outer
    sql_on: ${organizations.id} = ${organizations_member.organization_id} ;;
    relationship: one_to_many
  }

 #join: forum_topics {
 #  type: left_outer
 #  sql_on: ${tickets.forum_topic_id} = ${forum_topics.id} ;;
 #  relationship: many_to_one
 #}

 #join: brands {
 #  type: left_outer
 #  sql_on: ${tickets.brand_id} = ${brands.id} ;;
 #  relationship: many_to_one
 #}

  join: groups {
    type: left_outer
    sql_on: ${tickets.group_id} = ${groups.id} ;;
    relationship: many_to_one
  }

 #join: chats_groups_members {
 #  from: groups_members
 #  type: left_outer
 #  sql_on: ${chats_groups_members.user_id} = ${tickets_chats.assigned_agent_id} ;;
 #  relationship: many_to_many
 #}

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

# join: tickets_number_comments {
#   type: left_outer
#   sql_on: ${tickets_number_comments.ticket_id} = ${tickets.id} ;;
#   relationship: one_to_one
# }

# join: tickets_reopened {
#   type: left_outer
#   sql_on: ${tickets_reopened.ticket_id} = ${tickets.id} ;;
#   relationship: one_to_one
# }

# join: tickets_slas_policy {
#   type: left_outer
#   sql_on: ${tickets_slas_policy.ticket_id} = ${tickets.id} ;;
#   relationship: one_to_one
# }

# join: tickets_slas_policy_metrics_history {
#   type: left_outer
#   sql_on: ${tickets_slas_policy_metrics_history.sla_policy_id} = ${tickets_slas_policy.sla_policy_id} ;;
#   relationship: one_to_one
# }

  join: organization {
    from: dim_organization
    view_label: "Requester Organization Postgres DB Details"
    type: left_outer
    sql_on: ${requester.profile_organization_id} = ${organization.id} ;;
    relationship: one_to_one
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

 #join: tickets_chats {
 #  view_label: "Chats"
 #  type: left_outer
 #  sql_on: ${tickets_chats.ticket_id} = ${tickets.id} ;;
 #  relationship: one_to_many
 #}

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

  join: zd_jira_links {
    #view_label: "ΙLinked Jira Tickets"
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

  join: dim_jira_boards {
    from: dim_jira_boards
    view_label: "Ι Jira Boards"
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${dim_jira_boards.issue_id} ;;
    relationship: one_to_many
  }

  join: jira_slas {
    from: fact_jira_slas
    view_label: "Ι Jira SLAs"
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${jira_slas.issue_id} ;;
    relationship: one_to_many
  }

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

  # join: eor_employee_onboarding_flows {
  #   from: fact_eor_employee_onboarding_flows
  #   type: left_outer
  #   sql_on: lower(${requester.email}::text) = lower(${eor_employee_onboarding_flows.invited_employee_email}) and ${tickets.created_time} >= ${eor_employee_onboarding_flows.created_time} and ${tickets.created_time} <= ${eor_employee_onboarding_flows.deel_countersigned_ea_timestamp_time};;
  #   relationship: many_to_one
  # }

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

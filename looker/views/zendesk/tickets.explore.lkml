include: "../../views/zendesk/*.view.lkml"
include: "../../views/DBT_POSTGRES_RDS/*.view.lkml"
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

  join: tickets_tag_history {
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

  join: tickets_first_ever_assignee {
    type: left_outer
    relationship: one_to_one
    sql_on:  ${tickets_first_ever_assignee.ticket_id} = ${tickets.id};;
  }

  join: tickets_assignee_fact {
    type: left_outer
    sql_on: ${tickets.assignee_id} = ${tickets_assignee_fact.assignee_id} ;;
    relationship: many_to_one
  }

  join: requester {
    from: users
    relationship: many_to_one
    sql_on: ${tickets.requester_id} = ${requester.id} ;;
  }

  join: requester_facts {
    sql_on:  ${requester.id} = ${requester_facts.id} ;;
    relationship: one_to_one
  }

  join: requester_previous_tickets {
    from: tickets
    type: left_outer
    sql_on: ${tickets.requester_id} = ${requester_previous_tickets.requester_id} AND
          ${tickets.id} != ${requester_previous_tickets.id} AND
          ${tickets.created_date} < ${requester_previous_tickets.created_date};;
    relationship: one_to_many
  }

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


  join: tickets_first_time_solved {
    relationship: one_to_one
    sql_on: ${tickets_first_time_solved.ticket_id} = ${tickets.id} ;;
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

  join: forum_topics {
    type: left_outer
    sql_on: ${tickets.forum_topic_id} = ${forum_topics.id} ;;
    relationship: many_to_one
  }

  join: brands {
    type: left_outer
    sql_on: ${tickets.brand_id} = ${brands.id} ;;
    relationship: many_to_one
  }

  join: groups {
    type: left_outer
    sql_on: ${tickets.group_id} = ${groups.id} ;;
    relationship: many_to_one
  }

  join: tickets_rating {
    type: left_outer
    sql_on: ${tickets_rating.ticket_id} = ${tickets.id} ;;
    relationship: one_to_one
  }

  join: tickets_number_comments {
    type: left_outer
    sql_on: ${tickets_number_comments.ticket_id} = ${tickets.id} ;;
    relationship: one_to_one
  }

  join: tickets_reopened {
    type: left_outer
    sql_on: ${tickets_reopened.ticket_id} = ${tickets.id} ;;
    relationship: one_to_one
  }

  join: tickets_slas_policy {
    type: left_outer
    sql_on: ${tickets_slas_policy.ticket_id} = ${tickets.id} ;;
    relationship: one_to_one
  }

  join: tickets_slas_policy_metrics_history {
    type: left_outer
    sql_on: ${tickets_slas_policy_metrics_history.sla_policy_id} = ${tickets_slas_policy.sla_policy_id} ;;
    relationship: one_to_one
  }

  join: dim_organization {
    view_label: "Requester Organization Postgres DB Details"
    type: left_outer
    sql_on: ${requester.profile_organization_id} = ${dim_organization.id} ;;
    relationship: one_to_one
  }

join: tickets_chats {
  view_label: "Chats"
  type: left_outer
  sql_on: ${tickets_chats.ticket_id} = ${tickets.id} ;;
  relationship: one_to_many
}

  join: zd_jira_links {
    view_label: "Linked Jira Tickets"
    type: left_outer
    sql_on: ${zd_jira_links.ticket_id} = ${tickets.id} ;;
    relationship: one_to_many
  }

  join: tickets_escalations_to_emp_exp {
    from: tickets_escalations
    view_label: "Escalations to EX team"
    type: left_outer
    sql_on: ${tickets_escalations_to_emp_exp.ticket_id} = ${tickets.id} and
            ${tickets_escalations_to_emp_exp.escalation_type} = 'escalate_to_emp_exp' ;;
    relationship: one_to_one
  }

}

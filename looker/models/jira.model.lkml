connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
include: "../views/dbt_eor/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_jira/*.view.lkml"
include: "../views/dbt_jira/*/*.view.lkml"
include: "../views/dbt_zendesk/*.view.lkml"
include: "../views/dbt_zendesk/chat_loads/*.view.lkml"

################
#---EXPLORES---#
################

explore: product_roadmap_labels {}

explore: fact_jira_issues {
  join: fact_jira_sprints_history {
    from: fact_jira_sprints_history
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${fact_jira_sprints_history.issue_id} ;;
    relationship: one_to_many
  }

  join: fact_jira_issue_links {
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${fact_jira_issue_links.issue_id} ;;
    relationship: one_to_many
  }

  join: dim_jira_issue_labels {
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${dim_jira_issue_labels.issue_id} ;;
    relationship: one_to_many
  }

  join: dim_jira_boards {
    from: dim_jira_boards
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${dim_jira_boards.issue_id} ;;
    relationship: one_to_many
  }

  join: jira_slas {
    from: fact_jira_slas
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${jira_slas.issue_id} ;;
    relationship: one_to_many
    }

  join: jira_slas_frt {
    from: fact_jira_slas
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${jira_slas_frt.issue_id}
            and ${jira_slas_frt.sla_name} in ('Time to first response', 'FRT - Payroll Bugs');;
    relationship: one_to_one
  }

  join: jira_slas_ttr {
    from: fact_jira_slas
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${jira_slas_ttr.issue_id}
      and ${jira_slas_ttr.sla_name} in ('Resolution time', 'TTR - Payroll Bugs');;
    relationship: one_to_one
  }

  join: jira_status_duration {
    from: dim_jira_status_duration
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${jira_status_duration.issue_id} ;;
    relationship: one_to_one
  }

  join: slack_sd_escalated{
    from: dim_jira_slack_sd_escalated
    type: full_outer
    sql_on: ${fact_jira_issues.issue_key} = ${slack_sd_escalated.issue_key} ;;
    relationship: one_to_one
  }

  join: jira_subtasks {
    from: fact_jira_issues
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${jira_subtasks.epic_issue_id} and ${jira_subtasks.issue_type} = 'Subtask';;
    relationship: one_to_many
  }

  join: contract {
    from: fact_contracts
    view_label: "Contract"
    type: left_outer
    sql_on: ${fact_jira_issues.contract_oid} = ${contract.contract_oid} ;;
    relationship: many_to_one
  }

  join: contract_organization {
    from: dim_organization
    view_label: "Organization"
    type: left_outer
    sql_on: ${contract.organization_id} = ${contract_organization.organization_id} or ${fact_jira_issues.ea_redlining_organization_id} = ${contract_organization.organization_id};;
    relationship: many_to_one
  }

  join: zd_jira_links {
    view_label: "Ι Linked ZD Tickets"
    type: left_outer
    sql_on: ${zd_jira_links.jira_issue_id} = ${fact_jira_issues.id} ;;
    relationship: one_to_many
  }

  join: tickets {
    view_label: "Ι Linked ZD Tickets"
    type: left_outer
    sql_on: ${zd_jira_links.ticket_id} = ${tickets.id} ;;
    relationship: many_to_one
  }
    join: tickets_comment {
      view_label: "Ι ZD Tickets Comments"
      type: left_outer
      sql_on: ${tickets.id} = ${tickets_comment.ticket_id} ;;
      relationship: one_to_many
    }

    join: tickets_field_history {
      view_label: "Ι ZD Tickets Field History"
      type: left_outer
      sql_on: ${tickets.id} = ${tickets_field_history.ticket_id} ;;
      relationship: one_to_many
    }

    join: tickets_tag {
      view_label: "Ι ZD Tickets Tag"
      type: left_outer
      sql_on: ${tickets.id} = ${tickets_tag.ticket_id} ;;
      relationship: many_to_many
    }

    join: tickets_tag_history {
      view_label: "Ι ZD Tickets Tag History"
      type: left_outer
      sql_on: ${tickets.id} = ${tickets_tag_history.ticket_id} ;;
      relationship: many_to_many
    }

    join: tickets_close_dates {
      view_label: "Ι ZD Tickets Close Dates"
      type: left_outer
      sql_on: ${tickets.id} = ${tickets_close_dates.ticket_id} ;;
      relationship: one_to_one
    }

    join: assignee {
      view_label: "Ι ZD Assignee"
      from: users
      relationship: many_to_one
      sql_on: ${tickets.assignee_id} = ${assignee.id} ;;
    }

    join: tickets_first_ever_assignee {
      view_label: "Ι ZD First Assignee"
      type: left_outer
      relationship: one_to_one
      sql_on:  ${tickets_first_ever_assignee.ticket_id} = ${tickets.id};;
    }

    join: tickets_assignee_fact {
      view_label: "Ι ZD Assignee Fact"
      type: left_outer
      sql_on: ${tickets.assignee_id} = ${tickets_assignee_fact.assignee_id} ;;
      relationship: many_to_one
    }

    join: requester {
      view_label: "Ι ZD Requester"
      from: users
      relationship: many_to_one
      sql_on: ${tickets.requester_id} = ${requester.id} ;;
    }

    join: requester_facts {
      view_label: "Ι ZD Requester Facts"
      sql_on:  ${requester.id} = ${requester_facts.id} ;;
      relationship: one_to_one
    }

    join: requester_previous_tickets {
      view_label: "Ι ZD Requester Previous Tickets"
      from: tickets
      type: left_outer
      sql_on: ${tickets.requester_id} = ${requester_previous_tickets.requester_id} AND
          ${tickets.id} != ${requester_previous_tickets.id} AND
          ${tickets.created_date} < ${requester_previous_tickets.created_date};;
      relationship: one_to_many
    }

    join: tickets_commenter {
      view_label: "Ι ZD Tickets Commenter"
      from: users
      relationship: many_to_one
      sql_on: ${tickets_commenter.id} = ${tickets_comment.user_id} ;;
    }

    join: ticket_comment_response_times {
      view_label: "Ι ZD Tickets Comment Response Times"
      relationship: one_to_many
      sql_on: ${tickets_commenter.id} = ${ticket_comment_response_times.responding_agent_id} ;;
    }

    join: tickets_history_fact {
      view_label: "Ι ZD Tickets History Fact"
      relationship: one_to_one
      sql_on: ${tickets_history_fact.ticket_id} = ${tickets.id} ;;
    }


    join: tickets_first_time_solved {
      view_label: "Ι ZD Tickets First Time Resolved"
      relationship: one_to_one
      sql_on: ${tickets_first_time_solved.ticket_id} = ${tickets.id} ;;
    }


    join: organizations {
      view_label: "Ι ZD Organizations"
      type: left_outer
      sql_on: ${tickets.organization_id} = ${organizations.id} ;;
      relationship: many_to_one
    }

    join: organizations_member {
      view_label: "Ι ZD Organizations Member"
      type: left_outer
      sql_on: ${organizations.id} = ${organizations_member.organization_id} ;;
      relationship: one_to_many
    }

    join: forum_topics {
      view_label: "Ι ZD Forum Topics"
      type: left_outer
      sql_on: ${tickets.forum_topic_id} = ${forum_topics.id} ;;
      relationship: many_to_one
    }

    join: brands {
      view_label: "Ι ZD Brands"
      type: left_outer
      sql_on: ${tickets.brand_id} = ${brands.id} ;;
      relationship: many_to_one
    }

    join: groups {
      view_label: "Ι ZD Groups"
      type: left_outer
      sql_on: ${tickets.group_id} = ${groups.id} ;;
      relationship: many_to_one
    }

    join: tickets_rating {
      view_label: "Ι ZD Tickets Rating"
      type: left_outer
      sql_on: ${tickets_rating.ticket_id} = ${tickets.id} ;;
      relationship: one_to_one
    }

    join: tickets_number_comments {
      view_label: "Ι ZD Tickets Number Comments"
      type: left_outer
      sql_on: ${tickets_number_comments.ticket_id} = ${tickets.id} ;;
      relationship: one_to_one
    }

    join: tickets_reopened {
      view_label: "Ι ZD Tickets Reopened"
      type: left_outer
      sql_on: ${tickets_reopened.ticket_id} = ${tickets.id} ;;
      relationship: one_to_one
    }

    join: tickets_slas_policy {
      view_label: "Ι ZD Tickets SLA Policy"
      type: left_outer
      sql_on: ${tickets_slas_policy.ticket_id} = ${tickets.id} ;;
      relationship: one_to_one
    }

    join: tickets_slas_policy_metrics_history {
      view_label: "Ι ZD Tickets SLA Policy Metrics History"
      type: left_outer
      sql_on: ${tickets_slas_policy_metrics_history.sla_policy_id} = ${tickets_slas_policy.sla_policy_id} ;;
      relationship: one_to_one
    }

    join: tickets_status_duration {
      from: tickets_status_duration
      view_label: "Ι ZD Tickets Statuses duration"
      type: left_outer
      sql_on: ${tickets_status_duration.ticket_id} = ${tickets.id};;
      relationship: one_to_one
    }

    join: organization {
      from: dim_organization
      view_label: "Ι ZD Requester Organization Postgres DB Details"
      type: left_outer
      sql_on: ${requester.profile_organization_id} = ${organization.id} ;;
      relationship: one_to_one
    }

    join: enduser_profile {
      from: dim_profile
      view_label: "Ι ZD Requester Profile Postgres DB Details"
      type: left_outer
      sql_on: ${requester.email} = ${enduser_profile.email} ;;
      relationship: one_to_one
    }

    join: zd_chatloads_per_active {
      from: zd_chatloads_per_active
      view_label: "Ι ZD Support Ticket Rate"
      type: left_outer
      sql_on: ${zd_chatloads_per_active.ticket_id} = ${tickets.id} ;;
      relationship: one_to_one
    }

    join: tickets_chats {
      view_label: "Ι ZD Chats"
      type: left_outer
      sql_on: ${tickets_chats.ticket_id} = ${tickets.id} ;;
      relationship: one_to_many
    }

    join: tickets_escalations_to_emp_exp {
      from: tickets_escalations
      view_label: "Ι ZD Escalations to EX team"
      type: left_outer
      sql_on: ${tickets_escalations_to_emp_exp.ticket_id} = ${tickets.id};;
      relationship: one_to_one
    }

  join: tickets_norah_history_fact{
    relationship: one_to_one
    view_label: "Ι ZD Tickets Norah History Fact"
    sql_on: ${tickets_norah_history_fact.ticket_id} = ${tickets.id} ;;
  }

  join: employment_country {
    from: dim_country
    type: left_outer
    sql_on: ${fact_jira_issues.standardised_employment_country} = ${employment_country.country} ;;
    relationship: many_to_one
  }

  join: dim_profile {
    from: dim_profile
    type: left_outer
    sql_on: ${dim_profile.profile_id}::text = ${fact_jira_issues.deel_user_profile_id} ;;
    relationship: one_to_one
  }

  join: core_ops_country_owner {
    from: dim_core_ops_country_owner
    type: left_outer
    sql_on: ${core_ops_country_owner.country}::text = ${fact_jira_issues.standardised_employment_country} ;;
    relationship: one_to_many
  }

}

explore: dim_jira_bugs {
  join: fact_jira_issues {
    from: fact_jira_issues
    type: left_outer
    sql_on: ${dim_jira_bugs.id} = ${fact_jira_issues.id} ;;
    relationship: many_to_one
  }

  join: jira_slas {
    from: fact_jira_slas
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${jira_slas.issue_id} ;;
    relationship: one_to_many
  }
}


explore: fact_jira_sprints_history {
  join: fact_jira_issues {
    from: fact_jira_issues
    type: left_outer
    sql_on:  ${fact_jira_sprints_history.issue_id} = ${fact_jira_issues.id} ;;
    relationship: many_to_many
  }

  join: jira_slas {
    from: fact_jira_slas
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${jira_slas.issue_id} ;;
    relationship: one_to_many
  }
}

explore: legal_jiras {
  label: "Legal Jira"
  from: fact_jira_issues
  join: dim_jira_status_aggregations {
    from: dim_jira_status_aggregations
    type: left_outer
    sql_on: ${legal_jiras.id} = ${dim_jira_status_aggregations.id} ;;
    relationship: one_to_one
  }

  join: jira_slas {
    from: fact_jira_slas
    type: left_outer
    sql_on: ${legal_jiras.id} = ${jira_slas.issue_id} ;;
    relationship: one_to_many
  }
}

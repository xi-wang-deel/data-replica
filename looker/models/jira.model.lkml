connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_admin/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
include: "../views/dbt_eor/*.view.lkml"
include: "../views/dbt_product/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_jira/*/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_zendesk/*/*.view.lkml"
include: "../views/dbt_zendesk/chat_loads/*.view.lkml"
include: "../views/dbt_playvox/*/*.view.lkml"

################
#---EXPLORES---#
################

explore: product_roadmap_labels {}

explore: fact_jira_issues {
  label: "Issues"
  view_label: "» Fact Jira Issues"
  join: fact_jira_sprints_history {
    from: fact_jira_sprints_history
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${fact_jira_sprints_history.issue_id} ;;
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

  join: jira_status_duration {
    from: dim_jira_status_duration
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${jira_status_duration.issue_id} ;;
    relationship: one_to_one
  }

  join: jira_subtasks {
    from: fact_jira_issues
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${jira_subtasks.epic_issue_id} and ${jira_subtasks.issue_type} = 'Subtask';;
    relationship: one_to_many
  }

  join: child_issues {
    from: fact_jira_issues
    view_label: "Child Issues Facts"
    type: left_outer
    sql_on: ${child_issues.parent_id} = ${fact_jira_issues.id} ;;
    relationship: one_to_many
  }

  join: fact_jira_issue_links {
    view_label: "Linked Jira Issues"
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${fact_jira_issue_links.issue_id} ;;
    relationship: one_to_many
  }

  join: fact_jira_issues2 {
    from: fact_jira_issues
    view_label: "Linked Jira Issues Facts"
    type: left_outer
    sql_on: ${fact_jira_issues2.id} = ${fact_jira_issue_links.related_issue_id} ;;
    relationship: one_to_many
  }

  join: jira_slas2 {
    view_label: "Linked Jira Issues Slas"
    from: fact_jira_slas
    type: left_outer
    sql_on: ${fact_jira_issue_links.related_issue_id} = ${jira_slas2.issue_id} ;;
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
    sql_on: ${contract.organization_id} = ${contract_organization.organization_id} or ${fact_jira_issues.ea_redlining_organization_id} = ${contract_organization.organization_id}
            or ${fact_jira_issues.opsf_org_id} = ${contract_organization.organization_id};;
    relationship: many_to_one
  }

  join: customer_success_manager {
    from: customer_success_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${contract_organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

 #join: dim_deel_org_chart_relationships {
 #  view_label: "Fact Jira Issues"
 #  from: dim_deel_org_chart_relationships
 #  type: left_outer
 #  sql_on: ${fact_jira_issues.assignee_email} = ${dim_deel_org_chart_relationships.child_profile_work_email} ;;
 #  relationship: many_to_one
 #  fields: [dim_deel_org_chart_relationships.ops_view_pure_set*]
 #}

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
    fields: [tickets_view_pure_set*]
  }

  # join: tickets_comment {
  #   view_label: "Ι ZD Tickets Comments"
  #   type: left_outer
  #   sql_on: ${tickets.id} = ${tickets_comment.ticket_id} ;;
  #   relationship: one_to_many
  # }

  # join: tickets_field_history {
  #   view_label: "Ι ZD Tickets Field History"
  #   type: left_outer
  #   sql_on: ${tickets.id} = ${tickets_field_history.ticket_id} ;;
  #   relationship: one_to_many
  # }

  # join: tickets_tag {
  #   view_label: "Ι ZD Tickets Tag"
  #   type: left_outer
  #   sql_on: ${tickets.id} = ${tickets_tag.ticket_id} ;;
  #   relationship: many_to_many
  # }

  # join: tickets_close_dates {
  #   view_label: "Ι ZD Tickets Close Dates"
  #   type: left_outer
  #   sql_on: ${tickets.id} = ${tickets_close_dates.ticket_id} ;;
  #   relationship: one_to_one
  # }

   join: assignee {
     view_label: "Ι ZD Assignee"
     from: users
     relationship: many_to_one
     sql_on: ${tickets.assignee_id} = ${assignee.id} ;;
   }

    join: requester {
      view_label: "Ι ZD Requester"
      from: users
      relationship: many_to_one
      sql_on: ${tickets.requester_id} = ${requester.id} ;;
    }

  # join: tickets_commenter {
  #   view_label: "Ι ZD Tickets Commenter"
  #   from: users
  #   relationship: many_to_one
  #   sql_on: ${tickets_commenter.id} = ${tickets_comment.user_id} ;;
  # }

  # join: tickets_history_fact {
  #   view_label: "Ι ZD Tickets History Fact"
  #   relationship: one_to_one
  #   sql_on: ${tickets_history_fact.ticket_id} = ${tickets.id} ;;
  # }

  # join: organizations {
  #   view_label: "Ι ZD Organizations"
  #   type: left_outer
  #   sql_on: ${tickets.organization_id} = ${organizations.id} ;;
  #   relationship: many_to_one
  # }

  # join: organizations_member {
  #   view_label: "Ι ZD Organizations Member"
  #   type: left_outer
  #   sql_on: ${organizations.id} = ${organizations_member.organization_id} ;;
  #   relationship: one_to_many
  # }
#
    join: groups {
      view_label: "Ι ZD Groups"
      type: left_outer
      sql_on: ${tickets.group_id} = ${groups.id} ;;
      relationship: many_to_one
    }

  # join: tickets_rating {
  #   view_label: "Ι ZD Tickets Rating"
  #   type: left_outer
  #   sql_on: ${tickets_rating.ticket_id} = ${tickets.id} ;;
  #   relationship: one_to_one
  # }

  # join: tickets_status_duration {
  #   from: tickets_status_duration
  #   view_label: "Ι ZD Tickets Statuses duration"
  #   type: left_outer
  #   sql_on: ${tickets_status_duration.ticket_id} = ${tickets.id};;
  #   relationship: one_to_one
  # }

    join: organization {
      from: dim_organization
      view_label: "Ι ZD Requester Organization Postgres DB Details"
      type: left_outer
      sql_on: ${requester.profile_organization_id} = ${organization.id} ;;
      relationship: one_to_one
    }

  # join: enduser_profile {
  #   from: dim_profile
  #   view_label: "Ι ZD Requester Profile Postgres DB Details"
  #   type: left_outer
  #   sql_on: ${requester.email} = ${enduser_profile.email} ;;
  #   relationship: one_to_one
  # }

    join: zd_chatloads_per_active {
      from: zd_chatloads_per_active
      view_label: "Ι ZD Support Ticket Rate"
      type: left_outer
      sql_on: ${zd_chatloads_per_active.ticket_id} = ${tickets.id} ;;
      relationship: one_to_one
    }

 #  join: tickets_escalations_to_emp_exp {
 #    from: tickets_escalations
 #    view_label: "Ι ZD Escalations to EX team"
 #    type: left_outer
 #    sql_on: ${tickets_escalations_to_emp_exp.ticket_id} = ${tickets.id};;
 #    relationship: one_to_one
 #  }

 #join: tickets_norah_history_fact{
 #  relationship: one_to_one
 #  view_label: "Ι ZD Tickets Norah History Fact"
 #  sql_on: ${tickets_norah_history_fact.ticket_id} = ${tickets.id} ;;
 #}

  join: employment_country {
    view_label: "Dim Employment Country"
    from: dim_country
    type: left_outer
    sql_on: ${fact_jira_issues.standardised_employment_country} = ${employment_country.country} ;;
    relationship: many_to_one
  }

  join: ops_sd_country {
    view_label: "Dim OPS SD Country"
    from: dim_country
    type: left_outer
    sql_on: ${fact_jira_issues.ops_sd_country} = ${ops_sd_country.country} ;;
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

  join: master_country_teams {
    from: master_country_teams
    type: left_outer
    sql_on: ${fact_jira_issues.standardised_employment_country}::text = ${master_country_teams.country_name}::text ;;
    relationship: many_to_one
  }

  join: eor_redline_requests {
    from: eor_redline_requests
    fields: [is_applied_to_all_eor_employees]
    type: left_outer
    sql_on: ${eor_redline_requests.jira_issue_id} = ${fact_jira_issues.issue_key} ;;
    relationship: many_to_one
  }

 #join: playvox_deel__evaluations {
 #  from: playvox_deel__evaluations
 #  view_label: "Playvox"
 #  type: left_outer
 #  sql_on: ${playvox_deel__evaluations.zendesk_ticket_id} = ${tickets.id} ;;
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


}

# explore: dim_jira_bugs {
#   join: fact_jira_issues {
#     from: fact_jira_issues
#     type: left_outer
#     sql_on: ${dim_jira_bugs.id} = ${fact_jira_issues.id} ;;
#     relationship: many_to_one
#   }
#
#   join: jira_slas {
#     from: fact_jira_slas
#     type: left_outer
#     sql_on: ${fact_jira_issues.id} = ${jira_slas.issue_id} ;;
#     relationship: one_to_many
#   }
# }


explore: fact_jira_sprints_history {
  label: "Sprints History"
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

  # join: jira_changelog {
  #   from:  fact_jira_issues_changelog
  #   type:  left_outer
  #   sql_on: ${fact_jira_issues.id} = ${jira_changelog.issue_id} ;;
  #   relationship:  one_to_many
  # }

  join: jira_issue_status_history {
    from:fact_jira_sprint_issue_status_history
    type: left_outer
    sql_on: ${fact_jira_sprints_history.issue_id} = ${jira_issue_status_history.issue_id}
    and ${fact_jira_sprints_history.sprint_id} = ${jira_issue_status_history.sprint_id} ;;
    relationship: one_to_many
  }

  join: product_roadmap_labels {
    from: product_roadmap_labels
    type: left_outer
    sql_on: ${fact_jira_issues.id} = ${product_roadmap_labels.issue_id} ;;
    relationship: one_to_many
  }

}

 #explore: legal_jiras {
 #  label: "Legal Jira"
 #  from: fact_jira_issues
 #  join: dim_jira_status_aggregations {
 #    from: dim_jira_status_aggregations
 #    type: left_outer
 #    sql_on: ${legal_jiras.id} = ${dim_jira_status_aggregations.id} ;;
 #    relationship: one_to_one
 #  }
 #
 #  join: jira_slas {
 #    from: fact_jira_slas
 #    type: left_outer
 #    sql_on: ${legal_jiras.id} = ${jira_slas.issue_id} ;;
 #    relationship: one_to_many
 #  }
 #}

  explore: jira_agg_daily_backlog {
    label: "Daily Backlog"
    join: fact_jira_issues {
      view_label: "Jira Issues Details"
      from: fact_jira_issues
      type: left_outer
      sql_on: ${jira_agg_daily_backlog.issue_id} = ${fact_jira_issues.id} ;;
      relationship: many_to_one
      fields: [fact_jira_issues.issues_view_pure_set*]
    }

    join: jira_slas {
      from: fact_jira_slas
      type: left_outer
      sql_on: ${fact_jira_issues.id} = ${jira_slas.issue_id} ;;
      relationship: one_to_many
    }

    join: ops_sd_country {
      view_label: "Dim OPS SD Country"
      from: dim_country
      type: left_outer
      sql_on: ${fact_jira_issues.ops_sd_country} = ${ops_sd_country.country} ;;
      relationship: many_to_one
    }

    join: dim_deel_org_chart_relationships {
      view_label: "Jira Aggregated Daily Backlog"
      from: dim_deel_org_chart_relationships
      type: left_outer
      sql_on: ${jira_agg_daily_backlog.assignee_email} = ${dim_deel_org_chart_relationships.child_profile_work_email} ;;
      relationship: many_to_one
      fields: [dim_deel_org_chart_relationships.ops_view_pure_set*]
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

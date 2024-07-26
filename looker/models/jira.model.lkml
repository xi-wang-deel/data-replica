connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt_jira/*/*.view.lkml"

# Specific includes, order alphabetically
include: "../views/dbt/dim_country.view.lkml"
include: "../views/dbt_admin/dim_deel_org_chart_relationships.view.lkml"
include: "../views/dbt_admin/master_country_teams.view.lkml"
include: "../views/dbt_eor/dim_core_ops_country_owner.view.lkml"
include: "../views/dbt_eor/eor_redline_requests.view.lkml"
include: "../views/dbt_postgres_rds/dim_organization.view.lkml"
include: "../views/dbt_postgres_rds/dim_profile.view.lkml"
include: "../views/dbt_postgres_rds/fact_contracts.view.lkml"
include: "../views/dbt_sales/customer_success_manager.view.lkml"

include: "../views/dbt_playvox/*/playvox_deel__evaluations.view.lkml"
include: "../views/dbt_playvox/*/+playvox_deel__evaluations.view.lkml"
include: "../views/dbt_playvox/*/playvox_deel__sections.view.lkml"
include: "../views/dbt_playvox/*/+playvox_deel_sections.view.lkml"
include: "../views/dbt_playvox/*/playvox_deel__questions.view.lkml"
include: "../views/dbt_playvox/*/+playvox_deel_questions.view.lkml"

include: "../views/dbt_zendesk/*/groups.view.lkml"
include: "../views/dbt_zendesk/*/satisfaction_rating.view.lkml"
include: "../views/dbt_zendesk/*/+satisfaction_rating.view.lkml"
include: "../views/dbt_zendesk/*/tickets.view.lkml"
include: "../views/dbt_zendesk/*/+tickets.view.lkml"
include: "../views/dbt_zendesk/*/tickets_jira_links.view.lkml"
include: "../views/dbt_zendesk/*/users.view.lkml"
include: "../views/dbt_zendesk/*/+users.view.lkml"
include: "../views/dbt_zendesk/*/zendesk_support_deel__tickets_support_rate.view.lkml"
include: "../views/dbt_zendesk/*/+zendesk_support_deel__tickets_support_rate.view.lkml"

include: "../views/dbt_product/*.view.lkml"
include: "../views/dbt_postgres_rds/running_active_clients.view.lkml"
include: "../views/dbt_postgres_rds/running_30_d_active_contractors.view.lkml"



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
    sql_on: ${fact_jira_issues.issue_id} = ${fact_jira_sprints_history.issue_id} ;;
    relationship: one_to_many
  }

  join: dim_jira_issue_labels {
    type: left_outer
    sql_on: ${fact_jira_issues.issue_id} = ${dim_jira_issue_labels.issue_id} ;;
    relationship: one_to_many
  }

  join: dim_jira_boards {
    from: dim_jira_boards
    type: left_outer
    sql_on: ${fact_jira_issues.issue_id} = ${dim_jira_boards.issue_id} ;;
    relationship: one_to_many
  }

  join: jira_slas {
    from: fact_jira_slas
    type: left_outer
    sql_on: ${fact_jira_issues.issue_id} = ${jira_slas.issue_id} ;;
    relationship: one_to_many
    }

  join: jira_status_duration {
    from: dim_jira_status_duration
    type: left_outer
    sql_on: ${fact_jira_issues.issue_id} = ${jira_status_duration.issue_id} ;;
    relationship: one_to_one
  }

  join: issues_events_history {
    from: fact_jira_deel__events_history
    type: left_outer
    sql_on: ${fact_jira_issues.issue_id} = ${issues_events_history.issue_id} ;;
    relationship: one_to_many
  }

  join: jira_subtasks {
    from: fact_jira_issues
    type: left_outer
    sql_on: ${fact_jira_issues.issue_id} = ${jira_subtasks.epic_issue_id} and ${jira_subtasks.issue_type} = 'Subtask';;
    relationship: one_to_many
  }

  join: child_issues {
    from: fact_jira_issues
    view_label: "Child Issues Facts"
    type: left_outer
    sql_on: ${child_issues.parent_id} = ${fact_jira_issues.issue_id} ;;
    relationship: one_to_many
  }

  join: fact_jira_issue_links {
    view_label: "Linked Jira Issues"
    type: left_outer
    sql_on: ${fact_jira_issues.issue_id} = ${fact_jira_issue_links.issue_id} ;;
    relationship: one_to_many
  }

  join: fact_jira_issues2 {
    from: fact_jira_issues
    view_label: "Linked Jira Issues Facts"
    type: left_outer
    sql_on: ${fact_jira_issues2.issue_id} = ${fact_jira_issue_links.related_issue_id} ;;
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

  join: account_owner_direct_manager {
    from:  dim_deel_org_chart_relationships
    view_label: "Organization"
    type: left_outer
    relationship: many_to_many
    sql_on:  ${account_owner_direct_manager.child_profile_work_email} = ${contract_organization.account_owner_email};;
    fields: [custom_label_manager_email, custom_label_manager_name]
  }

  join: zd_jira_links {
    view_label: "Ι Linked ZD Tickets"
    type: left_outer
    sql_on: ${zd_jira_links.jira_issue_id} = ${fact_jira_issues.issue_id} ;;
    relationship: one_to_many
  }

  join: tickets {
    view_label: "Ι Linked ZD Tickets"
    type: left_outer
    sql_on: ${zd_jira_links.ticket_id} = ${tickets.id} ;;
    relationship: many_to_one
    fields: [tickets_view_pure_set*]
  }

  join: satisfaction_rating {
    view_label: "Ι Linked ZD Tickets"
    type: left_outer
    sql_on: ${satisfaction_rating.ticket_id} = ${tickets.id} ;;
    relationship: one_to_one
    fields: [csat_score]
  }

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

  join: groups {
    view_label: "Ι ZD Groups"
    type: left_outer
    sql_on: ${tickets.group_id} = ${groups.id} ;;
    relationship: many_to_one
  }

  join: organization {
    from: dim_organization
    view_label: "Ι ZD Requester Organization Postgres DB Details"
    type: left_outer
    sql_on: ${requester.profile_organization_id} = ${organization.id} ;;
    relationship: one_to_one
  }

  join: zendesk_support_deel__tickets_support_rate {
    from: zendesk_support_deel__tickets_support_rate
    view_label: "Ι ZD Support Ticket Rate"
    type: left_outer
    sql_on: ${zendesk_support_deel__tickets_support_rate.ticket_id} = ${tickets.id} ;;
    relationship: one_to_one
  }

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
    sql_on: ${fact_jira_issues.oshd_country} = ${ops_sd_country.country} ;;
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

   join: evaluations {
    from: playvox_deel__evaluations
    view_label: "Playvox"
    type: left_outer
    sql_on: ${evaluations.zendesk_ticket_id} = ${tickets.id} ;;
    relationship: one_to_one
  }

  join: sections {
    from: playvox_deel__sections
    view_label: "Playvox"
    type: left_outer
    sql_on: ${sections.evaluation_id} = ${evaluations.evaluation_id}
      and ${sections.scorecard_id} = ${evaluations.scorecard_id};;
    relationship: one_to_one
  }

  join: questions {
    from: playvox_deel__questions
    view_label: "Playvox"
    type: left_outer
    sql_on: ${questions.evaluation_id} = ${sections.evaluation_id}
           and ${questions.scorecard_id} = ${sections.scorecard_id}
           and ${questions.section_id} = ${sections.section_id} ;;
    relationship: one_to_one
  }

  join: fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${contract_organization.organization_id} = ${fact_admin_tags.organization_id}  ;;
  }

  join: active_clients {
    from: active_clients
    view_label: "ΙΙ Active Organizations (For Fintech Team Only)"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_jira_issues.created_at_date} = ${active_clients.date} ;;
  }

  join: active_contractors_30d {
    from: active_contractors_30d
    view_label: "ΙΙ Active Contractors (For Fintech Team Only)"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_jira_issues.created_at_date} = ${active_contractors_30d.date} ;;
  }
}



explore: fact_jira_sprints_history {
  label: "Sprints History"
  join: fact_jira_issues {
    from: fact_jira_issues
    type: left_outer
    sql_on:  ${fact_jira_sprints_history.issue_id} = ${fact_jira_issues.issue_id} ;;
    relationship: many_to_many
  }

  join: jira_slas {
    from: fact_jira_slas
    type: left_outer
    sql_on: ${fact_jira_issues.issue_id} = ${jira_slas.issue_id} ;;
    relationship: one_to_many
  }

  join: product_roadmap_labels {
    from: product_roadmap_labels
    type: left_outer
    sql_on: ${fact_jira_issues.issue_id} = ${product_roadmap_labels.issue_id} ;;
    relationship: one_to_many
  }

}


  explore: fact_jira__daily_activity {
    label: "Daily Activity"
    view_label: "» JIRA Daily Activity"
    join: fact_jira_issues {
      view_label: "Issues Details"
      from: fact_jira_issues
      type: left_outer
      sql_on: ${fact_jira__daily_activity.issue_id} = ${fact_jira_issues.issue_id} ;;
      relationship: many_to_one
      fields: [fact_jira_issues.issues_view_pure_set*]
    }

    join: jira_slas {
      from: fact_jira_slas
      type: left_outer
      sql_on: ${fact_jira_issues.issue_id} = ${jira_slas.issue_id} ;;
      relationship: one_to_many
    }

    join: ops_sd_country {
      view_label: "Dim OPS SD Country"
      from: dim_country
      type: left_outer
      sql_on: ${fact_jira_issues.oshd_country} = ${ops_sd_country.country} ;;
      relationship: many_to_one
    }

    join: dim_deel_org_chart_relationships {
      view_label: "» JIRA Daily Activity"
      from: dim_deel_org_chart_relationships
      type: left_outer
      sql_on: ${fact_jira__daily_activity.assignee_email} = ${dim_deel_org_chart_relationships.child_profile_work_email} ;;
      relationship: many_to_one
      fields: [dim_deel_org_chart_relationships.view_pure_set*]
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

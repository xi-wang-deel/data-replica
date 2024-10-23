connection: "snowflake_analytics"


# Standard includes
include: "../views/dbt_ops/base/*.view.lkml"
include: "../views/dbt_ops/refined/*.view.lkml"

include: "../views/dbt_ops/intryc/base/*.view.lkml"
include: "../views/dbt_ops/intryc/refined/*.view.lkml"

# Specific includes, order alphabetically
include: "../views/dbt_zendesk/base/tickets.view.lkml"
include: "../views/dbt_zendesk/refined/+tickets.view.lkml"
include: "../views/dbt_zendesk/base/users.view.lkml"
include: "../views/dbt_zendesk/refined/+users.view.lkml"
include: "../views/dbt_payroll/payroll/*/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
include: "../views/dbt_product/*.view.lkml"


################
#---EXPLORES---#
################

explore: dim_country_assignments {
  label: "Country Teams Table"
  view_label: "» Country Assignments"
}

explore: dim_entity_assignments {
  label: "Payroll Entity Assignments"
  view_label: "» Entity Assignments"

  join: contracts_per_prm {
    from: derived_contracts_per_prm_by_entity
    view_label: "Contracts per PRM"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_entity_assignments.legal_entity_id} = ${contracts_per_prm.payroll_legal_entity_id} ;;
  }

  join: dim_payroll_entities {
    view_label: "Payroll Entity details"
    type: full_outer
    relationship: many_to_one
    sql_on: ${dim_entity_assignments.legal_entity_id} = ${dim_payroll_entities.payroll_legal_entity_id} ;;
  }

  join:  admin_tags {
    from: fact_admin_tags
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_payroll_entities.organization_id} = ${admin_tags.organization_id}  ;;
  }
}

explore: fact_intryc_evaluations {
  label: "Intryc QA Evaluations"
  view_label: "» Evaluations"

  join: fact_intryc_questions_scores {
    from: fact_intryc_questions_scores
    view_label: "Questions"
    type: left_outer
    sql_on:
      ${fact_intryc_evaluations.evaluation_id} = ${fact_intryc_questions_scores.evaluation_id};;
    relationship: one_to_many
  }

  join: tickets {
    from: tickets
    view_label: "Zendesk Tickets Details"
    type: left_outer
    sql_on: ${fact_intryc_evaluations.zendesk_ticket_id} = ${tickets.id} ;;
    relationship: one_to_one
    fields: [tickets_view_pure_set*]
  }
}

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

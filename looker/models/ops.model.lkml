connection: "snowflake_analytics"


# Standard includes
include: "../views/dbt_ops/base/*.view.lkml"
include: "../views/dbt_ops/refined/*.view.lkml"

include: "../views/dbt_ops/intryc/base/*.view.lkml"
include: "../views/dbt_ops/intryc/refined/*.view.lkml"

# Specific includes, order alphabetically
include: "../views/dbt_zendesk/base/tickets.view.lkml"
include: "../views/dbt_zendesk/refined/+tickets.view.lkml"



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

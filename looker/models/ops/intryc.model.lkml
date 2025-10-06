connection: "snowflake_analytics"


# Source schema includes

include: "/looker/views/ops/intryc/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/ops/zendesk/*/*tickets.view.lkml"
include: "/looker/views/ops/zendesk/*/*users.view.lkml"


################
#---EXPLORES---#
################

explore: fact_intryc_evaluations {
  label: "Intryc QA Evaluations"
  view_label: "01 - Evaluations"

  join: fact_intryc_questions_scores {
    from: fact_intryc_questions_scores
    view_label: "02 - Questions"
    type: left_outer
    sql_on:
      ${fact_intryc_evaluations.evaluation_id} = ${fact_intryc_questions_scores.evaluation_id};;
    relationship: one_to_many
  }

  join: fact_intryc_disputes {
    from: fact_intryc_disputes
    view_label: "03 - Disputes"
    type: left_outer
    sql_on:
      ${fact_intryc_evaluations.evaluation_id} = ${fact_intryc_disputes.evaluation_id};;
    relationship: one_to_many
  }

  join: tickets {
    from: tickets
    view_label: "04 - Zendesk Tickets Details"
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

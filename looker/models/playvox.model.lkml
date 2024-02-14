connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt_zendesk/base/tickets.view.lkml"
include: "../views/dbt_playvox/base/playvox_deel__evaluations.view.lkml"
include: "../views/dbt_playvox/base/playvox_deel__questions.view.lkml"
include: "../views/dbt_playvox/base/playvox_deel__sections.view.lkml"
include: "../views/dbt_playvox/refined/+playvox_deel__evaluations.view.lkml"
include: "../views/dbt_playvox/refined/+playvox_deel_questions.view.lkml"
include: "../views/dbt_playvox/refined/+playvox_deel_sections.view.lkml"

################
#---EXPLORES---#
################



explore: playvox_evaluations {
    from:  playvox_deel__evaluations
    view_label: "Playvox"


  join: sections {
    from: playvox_deel__sections
    view_label: "Playvox"
    type: left_outer
    sql_on: ${sections.evaluation_id} = ${playvox_evaluations.evaluation_id}
      and ${sections.scorecard_id} = ${playvox_evaluations.scorecard_id};;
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

  join: tickets {
    from: tickets
    view_label: "Zendesk Tickets"
    type: left_outer
    sql_on: ${playvox_evaluations.zendesk_ticket_id} = ${tickets.id} ;;
    relationship: one_to_one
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

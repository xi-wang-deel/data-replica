connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt_zendesk/base/tickets.view.lkml"
include: "../views/dbt_zendesk/refined/+tickets.view.lkml"
include: "../views/dbt_zendesk/base/satisfaction_rating.view.lkml"
include: "../views/dbt_zendesk/refined/+satisfaction_rating.view.lkml"
include: "../views/dbt_zendesk/base/users.view.lkml"
include: "../views/dbt_zendesk/base/groups.view.lkml"
include: "../views/dbt_zendesk/base/voice_calls_metrics.view.lkml"
include: "../views/dbt_zendesk/refined/+voice_calls_metrics.view.lkml"
include: "../views/dbt_zendesk/base/tickets_history_fact.view.lkml"
include: "../views/dbt_zendesk/refined/+tickets_history_fact.view.lkml"
include: "../views/dbt_zendesk/base/tickets_field_history.view.lkml"
include: "../views/dbt_zendesk/refined/+tickets_field_history.view.lkml"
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
    description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/dbt_playvox/playvox_evaluations.md"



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
    fields: [tickets_view_pure_set*]
  }

  join: satisfaction_rating {
    view_label: "Zendesk Tickets"
    type: left_outer
    sql_on: ${playvox_evaluations.zendesk_ticket_id} = ${satisfaction_rating.ticket_id} ;;
    relationship: one_to_one
    fields: [l1_csat_score]
  }

 join: groups {
   view_label: "Zendesk Groups"
   type: left_outer
   sql_on: ${tickets.group_id} = ${groups.id} ;;
   relationship: many_to_one
   fields: [groups.name, groups.group_category]
 }

 join: assignee {
   view_label: "Zendesk Assignee"
   from: users
   relationship: many_to_one
   sql_on: ${tickets.assignee_id} = ${assignee.id} ;;
  fields: [assignee.name, assignee.pod_affiliation, assignee.support_team]
 }

 join: tickets_history_fact {
   view_label: "Zendesk Tickets History Fact"
   relationship: one_to_one
   sql_on: ${tickets_history_fact.ticket_id} = ${tickets.id} ;;
   fields: [tickets_history_fact.first_solved_date, tickets_history_fact.first_solved_or_closed_date, tickets_history_fact.solved_date, tickets_history_fact.solved_month]
 }

 join: tickets_field_history {
   view_label: "Zendesk Tickets Field History"
   type: left_outer
   sql_on: ${tickets.id} = ${tickets_field_history.ticket_id} ;;
   relationship: one_to_many
  fields: [tickets_field_history.assigned_agent_pod, tickets_field_history.count, tickets_field_history.cx_volume_status, tickets_field_history.cx_volume_updated_week]
 }

  join: voice_calls_metrics {
    from: voice_calls_metrics
    view_label: "Zendesk Voice Call Metrics"
    type: left_outer
    sql_on: ${voice_calls_metrics.ticket_id} = ${tickets.id} ;;
    relationship: one_to_many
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

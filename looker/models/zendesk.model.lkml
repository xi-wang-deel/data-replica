connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_alerting_system/*.view.lkml"
include: "../views/dbt_zendesk/chat_loads/*.view.lkml"
include: "../views/dbt_zendesk/cohere/*.view.lkml"

################
#---EXPLORES---#
################

explore: daily_alerts {}
explore: zd_chatloads_per_active {}
explore: help_support_fast_lane {}
explore: zendesk_issue_reporting {}
explore: chatbot_deflection {}
explore: zendesk_support_deel__country_tickets {
  label: "Benefits Chatload by Month and Country"
  description: "This Explore is for Benefits Zendesk Chatload aggregated by Month and Employee Country (based on Zendesk employee country field)"

  join: tickets {
    from: tickets
    view_label: "Tickets Details"
    type: left_outer
    sql_on:
      ${zendesk_support_deel__country_tickets.month_date} = ${tickets.created_date}
      and ${zendesk_support_deel__country_tickets.zendesk_employee_country} = ${zendesk_support_deel__country_tickets.zendesk_employee_country};;
    relationship: one_to_many
    fields: [tickets.tickets_view_pure_set*]
  }
}

explore: zendesk_agg_daily_backlog {
  label: "Zendesk Daily Backlog"
  join: tickets {
    view_label: "Tickets Details"
    from: tickets
    type: left_outer
    sql_on: ${zendesk_agg_daily_backlog.ticket_id} = ${tickets.id} ;;
    relationship: many_to_one
    fields: [tickets.tickets_view_pure_set*]
}
}



include: "../views/dbt_zendesk/ticket_comment_response_times.explore"
include: "../views/dbt_zendesk/tickets.explore"

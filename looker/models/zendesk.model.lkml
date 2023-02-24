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
explore: chatloads_30days {}
explore: chatloads_home_team_percontract {}
explore: chatloads_monthly {}
explore: chatloads_payments_peruser {}
explore: chatloads_per_active_contract {}
explore: zd_chatloads_per_active {}
explore: zd_cx_root_cause_aggregation {}
explore: help_support_fast_lane {}
explore: zendesk_issue_reporting {}
explore: chatbot_deflection {}

include: "../views/dbt_zendesk/agent.explore"
include: "../views/dbt_zendesk/agents_activity.explore"
include: "../views/dbt_zendesk/ticket_comment_response_times.explore"
include: "../views/dbt_zendesk/tickets.explore"

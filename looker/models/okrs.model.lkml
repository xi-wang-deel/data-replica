connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_okrs/*.view.lkml"
include: "../views/dbt_payments/*.view.lkml"

################
#---EXPLORES---#
################

explore: team_kpis {}
explore: team_kpis_history {}
explore: payment_rfis_kpi {}

explore: qa_and_automation_kpis {}

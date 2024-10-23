connection: "snowflake_analytics"

# Source schema includes
include: "../views/dbt_okrs/team_kpis.view.lkml"
include: "../views/dbt_okrs/team_kpis_history.view.lkml"

# Specific other schemas includes, order alphabetically

include: "../views/dbt_payments/fact_payment_rfis.view.lkml"

################
#---EXPLORES---#
################

explore: team_kpis {}
explore: team_kpis_history {}
explore: payment_rfis_kpi {}

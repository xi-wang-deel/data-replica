connection: "snowflake_analytics"

# Source schema includes
include: "../views/dbt_okrs/team_kpis.view.lkml"
include: "../views/dbt_okrs/team_kpis_history.view.lkml"

# Specific other schemas includes, order alphabetically


################
#---EXPLORES---#
################

explore: team_kpis {}
explore: team_kpis_history {}

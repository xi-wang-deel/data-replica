connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/_deprecated_views/objectives/team_kpis.view.lkml"
include: "/looker/views/_deprecated_views/objectives/team_kpis_history.view.lkml"

# Specific other schemas includes, order alphabetically


################
#---EXPLORES---#
################

explore: team_kpis {}
explore: team_kpis_history {}

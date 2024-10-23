connection: "snowflake_analytics"

# Source schema includes

include: "../views/dbt_deel_engage/*.view.lkml"


# Specific other schemas includes, order alphabetically


include: "../views/dbt_postgres_rds/dim_organization.view.lkml"



################
#---EXPLORES---#
################


explore: deel_engage_plugin_connection_activity {
  view_label: "Connection Activity"
  join: dim_organization {
    view_label: "Organization"
    relationship: many_to_one
    sql_on: ${deel_engage_plugin_connection_activity.organization_id} = ${dim_organization.organization_id} ;;
  }
}



explore: dim_deel_engage_plugin_connections {
  view_label: "Plugin Connections"
  join: dim_organization {
    type: left_outer
    view_label: "Organization"
    relationship: many_to_one
    sql_on: ${dim_deel_engage_plugin_connections.organization_id} = ${dim_organization.organization_id} ;;
  }
}

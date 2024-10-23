connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_deel_hr/*.view.lkml"
include: "../views/dbt_success/*.view.lkml"
include: "../views/dbt_success/*/*.view.lkml"
include: "../views/dbt_contracts/*.view.lkml"
include: "../views/dbt_admin/*.view.lkml"
include: "../views/dbt_deel_engage/*.view.lkml"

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

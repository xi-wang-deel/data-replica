connection: "snowflake_analytics"

# Standard includes
# Specific includes, order alphabetically
include: "../views/dbt_admin/*.view.lkml"

################
#---EXPLORES---#
################

explore: snowflake_sensitive_column_usage {
  view_label: "Snowflake Sensitive Column Usage"

  join: snowflake_sensitive_table_usage {
    view_label: "Snowflake Sensitive Table Usage"
    type: left_outer
    relationship: one_to_one
    sql_on: ${snowflake_sensitive_column_usage.query_id} = ${snowflake_sensitive_table_usage.query_id} ;;
  }
}
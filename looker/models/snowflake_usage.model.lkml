connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/data/*/*/snowflake_sensitive_column_usage.view.lkml"
include: "/looker/views/data/*/*/snowflake_sensitive_table_usage.view.lkml"
include: "/looker/views/data/*/*/snowflake_column_lineage_paths.view.lkml"
include: "/looker/views/data/*/looker_query_history.view.lkml"

# Specific other schemas includes, order alphabetically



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

  join: snowflake_column_lineage_paths {
    view_label: "Snowflake Column Lineage"
    type: left_outer
    relationship: many_to_one
    sql_on: ${snowflake_sensitive_column_usage.reference} = ${snowflake_column_lineage_paths.table_reference}
    AND ${snowflake_sensitive_column_usage.column_name} = ${snowflake_column_lineage_paths.column_name}
    ;;
  }

  join: looker_query_history {
    view_label: "Looker Query History"
    type: left_outer
    relationship: many_to_one
    sql_on: ${snowflake_sensitive_column_usage.query_id} = ${looker_query_history.snowflake_query_id}
          ;;
  }

}

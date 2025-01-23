view: snowflake_column_lineage_paths {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.snowflake_column_lineage_paths
   -- if prod -- analytics.data_internal.snowflake_column_lineage_paths
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ALAIN_ALAFRIZ' ;;
## Created date:06/25/24;;
## Updated date:06/25/24;;
## Description: 'Table containing all possible lineages of each column in the form of paths.' ;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: node {
    type: string
    sql: ${TABLE}.node ;;
    description: "Column identifier following the format {model_name}.{column_name}"
  }

  dimension: table_reference {
    type: string
    sql: ${TABLE}.table_reference ;;
    description: "Full table name of the table"
  }

  dimension: column_name {
    type: string
    sql: ${TABLE}.column_name ;;
    description: "Raw column name"
  }

  dimension: paths {
    type: string
    sql: ${TABLE}.paths ;;
    description: "All possible lineages leading to the column. If there are multiple lineages, these are comma-separated."
  }

  dimension: source_nodes {
    type: string
    sql: ${TABLE}.source_nodes ;;
    description: "All of the first nodes, or raw source nodes, of each possible path to the column."
  }

  dimension: sensitive_source_nodes {
    type: string
    sql: ${TABLE}.sensitive_source_nodes ;;
    description: "All of the sensitive first nodes, or raw source nodes, of each possible path to the column."
  }

  dimension: source_tables {
    type: string
    sql: ${TABLE}.source_tables ;;
    description: "All of the raw source tables that feed the column"
  }

  dimension: is_sensitive {
    type: yesno
    sql: ${TABLE}.is_sensitive ;;
    description: "Boolean indicating if the columns contain sensitive data (based on source column, but applies to target column also)"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}

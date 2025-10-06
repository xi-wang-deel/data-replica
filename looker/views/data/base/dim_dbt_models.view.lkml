view: dim_dbt_models {
  sql_table_name:
    -- if dev -- dev_analytics.data_internal.dim_dbt_models
    -- if prod -- analytics.data_internal.dim_dbt_models
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:01/21/24;;
## Updated date:09/22/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      sub_directory,
      table_reference,
      materialization_type,
      is_described,
      is_testing_required,
      is_pk_tested,
      is_group_assigned
    ]
  }

##################
#---DIMENSIONS---#
##################

#{

  dimension: node_id {
    type: string
    sql: ${TABLE}.node_id ;;
    description: "Unique identifier for the node (unique_id from BaseNode)"
  }

  dimension: group_name {
    group_label: "Group Dimensions"
    type: string
    sql: ${TABLE}.group_name ;;
    description: "Group for the node"
  }

  dimension: slack_group_id {
    group_label: "Group Dimensions"
    type: string
    sql: ${TABLE}.slack_group_id ;;
    description: "The slack group assigned to the group['owner'] object"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "Description of the node"
  }

  dimension: table_reference {
    type: string
    sql: ${TABLE}.table_reference ;;
    description: "Combined string using table database, schema, and name"
  }

  dimension: parent_directory {
    type: string
    sql: ${TABLE}.parent_directory ;;
    description: "Parent directory for all models within the models/analytics or models/transformation directories (ie. marts, intermediate, staging)"
  }

  dimension: sub_directory {
    type: string
    sql: ${TABLE}.sub_directory ;;
    description: "Sub directory within the marts, intermediate, and staging directories"
  }

  dimension: database {
    type: string
    sql: ${TABLE}.database ;;
    description: "Database for the node"
  }

  dimension: schema {
    type: string
    sql: ${TABLE}.schema ;;
    description: "Snowflake schema for the node"
  }

  dimension: model {
    type: string
    sql: ${TABLE}.model ;;
    description: "Node name"
  }

  dimension: resource_type {
    type: string
    sql: ${TABLE}.resource_type ;;
    description: "The type of resource (model, test, operation, etc.)"
  }

  dimension: materialization_type {
    type: string
    sql: ${TABLE}.materialization_type ;;
    description: "The type of materialization for the node, pulled from the config object (ie. table, view, incremental)"
  }

  dimension: num_model_dependencies {
    type: number
    sql: ${TABLE}.num_model_dependencies ;;
    description: "Number of dependencies, specifically the node dependency object"
  }

  dimension: num_child_references {
    type: number
    sql: ${TABLE}.num_child_references ;;
    description: "Number of downstream models that reference the given node"
  }

  dimension: num_columns {
    group_label: "Column Counts"
    type: number
    sql: ${TABLE}.num_columns ;;
    description: "The number of columns that are active present in the Snowflake Information Schema"
  }

  dimension: num_columns_overdefined {
    group_label: "Column Counts"
    type: number
    sql: ${TABLE}.num_columns_overdefined ;;
    description: "The number of columns that are defined on a model yml file, but NOT present in the Snowflake Information Schema"
  }

  dimension: num_columns_defined {
    group_label: "Column Counts"
    type: number
    sql: ${TABLE}.num_columns_defined ;;
    description: "The number of columns that are defined on a model yml file and active in Snowflake"
  }

  dimension: num_columns_undefined {
    group_label: "Column Counts"
    type: number
    sql: ${TABLE}.num_columns_undefined ;;
    description: "The number of columns that are not defined on a model yml file, but present in the Snowflake Information Schema"
  }

  dimension: num_columns_described {
    group_label: "Column Counts"
    type: number
    sql: ${TABLE}.num_columns_described ;;
    description: "The number of defined and active columns with a description present (we remove whitespace and cases where the description is double quotes or 'TBD')"
  }

  dimension: num_columns_undescribed {
    group_label: "Column Counts"
    type: number
    sql: ${TABLE}.num_columns_undescribed ;;
    description: "The number of columns that are active in Snowflake, but lack a description (we remove whitespace and cases where the description is double quotes or 'TBD')"
  }

  dimension: is_pk_tested {
    group_label: "Model Booleans"
    type: yesno
    sql: ${TABLE}.is_primary_key_tested ;;
    description: "Returns TRUE if a column has both unique and not_null testing applied"
  }

  dimension: is_described {
    group_label: "Model Booleans"
    type: yesno
    sql: ${TABLE}.is_described ;;
    description: "Boolean field showing if a model has a description present"
  }

  dimension: is_testing_required {
    group_label: "Model Booleans"
    type: yesno
    sql: ${TABLE}.is_testing_required ;;
    description: "Returns TRUE if a model is either in the staging directory or containing multiple model dependencies"
  }

  dimension: is_group_assigned {
    group_label: "Model Booleans"
    type: yesno
    sql: ${TABLE}.is_group_assigned ;;
    description: "Returns TRUE if the model has a dbt group assigned"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp indicating when the node was created"
  }

  dimension: model_dependencies {
    type: string
    sql: ${TABLE}.model_dependencies ;;
    description: "Array of nodes that the parent node is dependent on"
  }

  dimension: child_references {
    type: string
    sql: ${TABLE}.child_references ;;
    description: "Array of downstream nodes that reference the given node"
  }

  dimension: sources {
    type: string
    sql: ${TABLE}.sources ;;
    description: "Sources the node depends on"
  }

  dimension: tags {
    type: string
    sql: ${TABLE}.tags ;;
    description: "Tags associated with the node"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_models {
    group_label: "Model Measures"
    hidden: no
    type: count
    description: "Count of nodes (dbt models)"
    drill_fields: [detail*]
  }

#}

}

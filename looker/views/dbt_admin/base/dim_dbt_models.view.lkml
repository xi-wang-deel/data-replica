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
## Updated date:01/21/24;;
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
      model_type,
      materialization_type,
      is_described,
      is_pk_tested,
      is_enabled
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key"
  }

  dimension: table_reference {
    type: string
    sql: ${TABLE}.table_reference ;;
    description: ""
  }

  dimension: parent_directory {
    type: string
    sql: ${TABLE}.parent_directory ;;
    description: ""
  }

  dimension: sub_directory {
    type: string
    sql: ${TABLE}.sub_directory ;;
    description: ""
  }

  dimension: database {
    type: string
    sql: ${TABLE}.database ;;
    description: ""
  }

  dimension: schema {
    type: string
    sql: ${TABLE}.schema ;;
    description: ""
  }

  dimension: model {
    type: string
    sql: ${TABLE}.model ;;
    description: ""
  }

  dimension: model_type {
    type: string
    sql: ${TABLE}.model_type ;;
    description: ""
  }

  dimension: materialization_type {
    type: string
    sql: ${TABLE}.materialization_type ;;
    description: ""
  }

  dimension: model_dependencies {
    type: string
    sql: ${TABLE}.model_dependencies ;;
    description: ""
  }

  dimension: num_model_dependencies {
    type: number
    sql: ${TABLE}.num_model_dependencies ;;
    description: ""
  }


  dimension: num_columns_defined {
    hidden: yes
    type: number
    sql: ${TABLE}.num_columns_defined ;;
    description: ""
  }

  dimension: num_columns_described {
    hidden: yes
    type: number
    sql: ${TABLE}.num_columns_described ;;
    description: ""
  }

  dimension: num_columns_undescribed {
    hidden: yes
    type: number
    sql: ${TABLE}.num_columns_undescribed ;;
    description: ""
  }

  dimension: is_described {
    group_label: "Model Booleans"
    type: yesno
    sql: ${TABLE}.is_described ;;
    description: ""
  }

  dimension: is_pk_tested {
    group_label: "Model Booleans"
    type: yesno
    sql: ${TABLE}.is_primary_key_tested ;;
    description: ""
  }

  dimension: is_enabled {
    group_label: "Model Booleans"
    type: yesno
    sql: ${TABLE}.is_enabled ;;
    description: ""
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_models {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}

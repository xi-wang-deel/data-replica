view: dim_dbt_models {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_admin.dim_dbt_models
    -- if prod -- analytics.dbt_admin.dim_dbt_models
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
      table_reference,
      model_type,
      materialization_type,
      is_described,
      is_primary_key_tested,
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

  dimension: macro_dependencies {
    type: string
    sql: ${TABLE}.macro_dependencies ;;
    description: ""
  }

  dimension: hard_coded_references {
    type: string
    sql: ${TABLE}.hard_coded_references ;;
    description: ""
  }

  dimension: num_hardcoded_references {
    type: number
    sql: ${TABLE}.num_hardcoded_references ;;
    description: ""
  }

  dimension: num_columns_defined {
    type: number
    sql: ${TABLE}.num_columns_defined ;;
    description: ""
  }

  dimension: num_columns_described {
    type: number
    sql: ${TABLE}.num_columns_described ;;
    description: ""
  }

  dimension: num_stg_depend_stg {
    type: number
    sql: ${TABLE}.num_stg_depend_stg ;;
    description: ""
  }

  dimension: num_stg_depend_int_mart {
    type: number
    sql: ${TABLE}.num_stg_depend_int_mart ;;
    description: ""
  }

  dimension: num_tests {
    type: number
    sql: ${TABLE}.num_tests ;;
    description: ""
  }

  dimension: is_described {
    type: yesno
    sql: ${TABLE}.is_described ;;
    description: ""
  }

  dimension: is_primary_key_tested {
    type: yesno
    sql: ${TABLE}.is_primary_key_tested ;;
    description: ""
  }

  dimension: is_enabled {
    type: yesno
    sql: ${TABLE}.is_enabled ;;
    description: ""
  }

  dimension: is_source_unused {
    type: yesno
    sql: ${TABLE}.is_source_unused ;;
    description: ""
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

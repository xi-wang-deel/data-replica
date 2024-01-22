include: "/looker/views/dbt_admin/base/dim_dbt_models.view.lkml"

view: +dim_dbt_models {

##################
#---- model MEASURES----#
##################

#{

  measure: sum_hardcoded_references {
    type: sum
    sql: ${TABLE}.num_hardcoded_references ;;
    description: ""
  }

  measure: sum_columns_defined {
    type: sum
    sql: ${TABLE}.num_columns_defined ;;
    description: ""
  }

  measure: sum_columns_described {
    type: sum
    sql: ${TABLE}.num_columns_described ;;
    description: ""
  }

  measure: pct_columns_described {
    type: number
    value_format_name: percent_2
    sql: ${sum_columns_described} / nullif(${sum_columns_defined}, 0) ;;
    description: ""
  }

  measure: sum_stg_depend_stg {
    type: sum
    sql: ${TABLE}.num_stg_depend_stg ;;
    description: ""
  }

  measure: sum_stg_depend_int_mart {
    type: sum
    sql: ${TABLE}.num_stg_depend_int_mart ;;
    description: ""
  }

  measure: count_models_described {
    type: count
    filters: [is_described: "Yes"]
    description: ""
  }

  measure: pct_models_described {
    type: number
    value_format_name: percent_2
    sql: ${count_models_described} / nullif(${count}, 0) ;;
    description: ""
  }

  measure: count_models_tested_primary_key {
    type: count
    filters: [is_primary_key_tested: "Yes"]
    description: ""
  }

  measure: pct_models_tested_primary_key {
    type: number
    value_format_name: percent_2
    sql: ${count_models_tested_primary_key} / nullif(${count}, 0) ;;
    description: ""
  }

  measure: sum_tests {
    type: sum
    sql: ${TABLE}.num_tests ;;
    description: ""
  }

  measure: count_sources_unused {
    type: count
    filters: [is_source_unused: "Yes"]
    description: ""
  }

#}

}

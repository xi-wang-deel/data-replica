include: "/looker/views/dbt_admin/base/dim_dbt_models.view.lkml"

view: +dim_dbt_models {

##################
#---- model MEASURES----#
##################

#{

  measure: sum_columns_defined {
    type: sum
    sql: ${TABLE}.num_columns_defined ;;
    description: ""
    drill_fields: [detail*, num_columns_defined, num_columns_described, pct_columns_described]
  }

  measure: sum_columns_undescribed {
    type: sum
    sql: ${num_columns_undescribed};;
    description: ""
    drill_fields: [detail*, num_columns_defined, num_columns_undescribed,  num_columns_described, pct_columns_described]
  }

  measure: sum_columns_described {
    type: sum
    sql: ${TABLE}.num_columns_described ;;
    description: ""
    drill_fields: [detail*, num_columns_defined, num_columns_described, pct_columns_described]
  }

  measure: pct_columns_described {
    type: number
    value_format_name: percent_2
    sql: ${sum_columns_described} / nullif(${sum_columns_defined}, 0) ;;
    description: ""
    drill_fields: [detail*, num_columns_defined, num_columns_described, pct_columns_described]
  }

  measure: sum_model_dependencies {
    type: sum
    sql: ${num_model_dependencies};;
    description: ""
    drill_fields: [detail*]
  }

  measure: count_models_described {
    type: count
    filters: [is_described: "Yes"]
    description: ""
    drill_fields: [detail*]
  }

  measure: count_models_undescribed{
    type: count
    filters: [is_described: "No"]
    description: ""
    drill_fields: [detail*]
  }

  measure: pct_models_described {
    type: number
    value_format_name: percent_2
    sql: ${count_models_described} / nullif(${count_models}, 0) ;;
    description: ""
    drill_fields: [detail*]
  }

  measure: count_models_tested_pk {
    type: count
    filters: [is_pk_tested: "Yes"]
    description: ""
    drill_fields: [detail*]
  }

  measure: count_models_untested_pk {
    type: count
    filters: [is_pk_tested: "No"]
    description: ""
    drill_fields: [detail*]
  }

  measure: pct_models_tested_pk {
    type: number
    value_format_name: percent_2
    sql: ${count_models_tested_pk} / nullif(${count_models}, 0) ;;
    description: ""
    drill_fields: [detail*]
  }

#}

}

include: "/looker/views/dbt_admin/base/dim_dbt_models.view.lkml"

view: +dim_dbt_models {

##################
#---- model MEASURES----#
##################

#{

  measure: sum_columns_defined {
    type: sum
    sql: ${TABLE}.num_columns_defined ;;
    description: "Sum of columns that are defined in a dbt models yml file"
    drill_fields: [detail*, num_columns_defined, num_columns_described, pct_columns_described]
  }

  measure: sum_columns_undescribed {
    type: sum
    sql: ${num_columns_undescribed};;
    description: "Sum of columns that are defined on a model yml, but not described"
    drill_fields: [detail*, num_columns_defined, num_columns_undescribed,  num_columns_described, pct_columns_described]
  }

  measure: sum_columns_described {
    type: sum
    sql: ${TABLE}.num_columns_described ;;
    description: "Sum of columns that have a description present in the model yml file"
    drill_fields: [detail*, num_columns_defined, num_columns_described, pct_columns_described]
  }

  measure: pct_columns_described {
    type: number
    value_format_name: percent_2
    sql: ${sum_columns_described} / nullif(${sum_columns_defined}, 0) ;;
    description: "Ratio of columns that have descriptions, out of all defined columns"
    drill_fields: [detail*, num_columns_defined, num_columns_described, pct_columns_described]
  }

  measure: sum_model_dependencies {
    type: sum
    sql: ${num_model_dependencies};;
    description: "Sum of dependent nodes across dbt models"
    drill_fields: [detail*]
  }

  measure: count_models_described {
    type: count
    filters: [is_described: "Yes"]
    description: "Count of models that have a description present"
    drill_fields: [detail*]
  }

  measure: count_models_undescribed{
    type: count
    filters: [is_described: "No"]
    description: "Count of model with no description in the model yml"
    drill_fields: [detail*]
  }

  measure: pct_models_described {
    type: number
    value_format_name: percent_2
    sql: ${count_models_described} / nullif(${count_models}, 0) ;;
    description: "Ratio of models described, out of all models"
    drill_fields: [detail*]
  }

  measure: count_models_tested_pk {
    type: count
    filters: [is_pk_tested: "Yes"]
    description: "Count of models that have a primary key tested, meaning at least one model has a column with both unique and not_null tests applied"
    drill_fields: [detail*]
  }

  measure: count_models_untested_pk {
    type: count
    filters: [is_pk_tested: "No"]
    description: "Count of models without a column testing both unique and not_null"
    drill_fields: [detail*]
  }

  measure: pct_models_tested_pk {
    type: number
    value_format_name: percent_2
    sql: ${count_models_tested_pk} / nullif(${count_models}, 0) ;;
    description: "Ratio of models that have a primary key tested, out of all models"
    drill_fields: [detail*]
  }

#}

}

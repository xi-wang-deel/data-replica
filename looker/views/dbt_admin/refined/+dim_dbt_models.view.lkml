include: "/looker/views/dbt_admin/base/dim_dbt_models.view.lkml"

view: +dim_dbt_models {

##################
#---- model MEASURES----#
##################

#{

  measure: sum_columns {
    group_label: "Column Measures"
    type: sum
    sql: ${TABLE}.num_columns ;;
    description: "Sum of columns that are present in the Snowflake Information Schema"
    drill_fields: [detail*, sum_columns]
  }

  measure: sum_columns_defined {
    group_label: "Column Measures"
    type: sum
    sql: ${TABLE}.num_columns_defined ;;
    description: "Sum of columns that are defined in a dbt models yml file and present in the Snowflake Information Schema"
    drill_fields: [detail*, num_columns_defined]
  }

  measure: sum_columns_overdefined {
    group_label: "Column Measures"
    type: sum
    sql: ${TABLE}.num_columns_overdefined ;;
    description: "Sum of columns that are defined on a model yml file, but not present in the Snowflake Information Schema"
    drill_fields: [detail*, num_columns, num_columns_overdefined]
  }

  measure: sum_columns_undefined {
    group_label: "Column Measures"
    type: sum
    sql: ${TABLE}.num_columns_undefined ;;
    description: "Sum of columns that are not defined in a dbt models yml file, but present in the Snowflake Information Schema"
    drill_fields: [detail*, num_columns, num_columns_undefined]
  }

  measure: sum_columns_undescribed {
    group_label: "Column Measures"
    type: sum
    sql: ${num_columns_undescribed};;
    description: "Sum of columns that are defined on a model yml, present in Snowflake, but not described. Note, we remove whitespace and cases where the description is double quotes or 'TBD'."
    drill_fields: [detail*, num_columns, num_columns_undescribed,  num_columns_described, pct_columns_described]
  }

  measure: sum_columns_described {
    group_label: "Column Measures"
    type: sum
    sql: ${TABLE}.num_columns_described ;;
    description: "Sum of columns that have a description present in the model yml file, and are active in Snowflake. Note, we remove whitespace and cases where the description is double quotes or 'TBD'."
    drill_fields: [detail*, num_columns, num_columns_described, pct_columns_described]
  }

  measure: pct_columns_defined {
    group_label: "Column Measures"
    type: number
    value_format_name: percent_2
    sql: ifnull(${sum_columns_defined}, 0) / nullif(${sum_columns}, 0) ;;
    description: "Ratio of columns that are defined, out of all columns"
    drill_fields: [detail*, num_columns, num_columns_described, pct_columns_described]
  }

  measure: pct_columns_described {
    group_label: "Column Measures"
    type: number
    value_format_name: percent_2
    sql: ifnull(${sum_columns_described}, 0) / nullif(${sum_columns}, 0) ;;
    description: "Ratio of columns that have descriptions, out of all columns. Note, we remove whitespace and cases where the description is double quotes or 'TBD'."
    drill_fields: [detail*, num_columns, num_columns_described, pct_columns_described]
  }

  measure: sum_model_dependencies {
    group_label: "Model Measures"
    type: sum
    sql: ${num_model_dependencies};;
    description: "Sum of dependent nodes across dbt models"
    drill_fields: [detail*]
  }

  measure: sum_child_references {
    group_label: "Model Measures"
    type: sum
    sql: ${num_child_references};;
    description: "Sum of child nodes that reference the given node"
    drill_fields: [detail*]
  }

  measure: count_models_described {
    group_label: "Model Measures"
    type: count
    filters: [is_described: "Yes"]
    description: "Count of models that have a description present"
    drill_fields: [detail*]
  }

  measure: count_models_undescribed{
    group_label: "Model Measures"
    type: count
    filters: [is_described: "No"]
    description: "Count of model with no description in the model yml"
    drill_fields: [detail*]
  }

  measure: pct_models_described {
    group_label: "Model Measures"
    type: number
    value_format_name: percent_2
    sql: ${count_models_described} / nullif(${count_models}, 0) ;;
    description: "Ratio of models described, out of all models"
    drill_fields: [detail*]
  }

  measure: count_models_testing_required {
    group_label: "Model Measures"
    type: count
    filters: [is_testing_required: "Yes"]
    description: "Count of models that are either in the staging directory or contain multiple dependencies"
    drill_fields: [detail*]
  }

  measure: count_models_assigned {
    group_label: "Model Measures"
    type: count
    filters: [is_group_assigned: "Yes"]
    description: "Count of models that have a dbt group assigned"
    drill_fields: [detail*]
  }

  measure: count_models_unassigned {
    group_label: "Model Measures"
    type: count
    filters: [is_group_assigned: "No"]
    description: "Count of models that are missing a dbt group assignment"
    drill_fields: [detail*]
  }

  measure: pct_models_assigned {
    group_label: "Model Measures"
    type: number
    value_format_name: percent_2
    sql: ${count_models_assigned} / nullif(${count_models}, 0) ;;
    description: "Ratio of models that have a dbt group assigned, out of all models"
    drill_fields: [detail*]
  }

  measure: count_models_tested {
    group_label: "Model Measures"
    type: count
    filters: [is_pk_tested: "Yes", is_testing_required: "Yes"]
    description: "Count of models that have a primary key tested, meaning at least one model has a column with both unique and not_null tests applied. Only accounting for models with testing required."
    drill_fields: [detail*]
  }

  measure: count_models_untested {
    group_label: "Model Measures"
    type: count
    filters: [is_pk_tested: "No", is_testing_required: "Yes"]
    description: "Count of models without a column testing both unique and not_null. Only accounting for models with testing required."
    drill_fields: [detail*]
  }

  measure: pct_models_tested {
    group_label: "Model Measures"
    type: number
    value_format_name: percent_2
    sql: ${count_models_tested} / nullif(${count_models_testing_required}, 0) ;;
    description: "Ratio of models that have a primary key tested, out of all models. Only accounting for models with testing required."
    drill_fields: [detail*]
  }

#}

}

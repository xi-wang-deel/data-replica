include: "/looker/views/dbt_eor/base/eor_quote_validation_logs.view.lkml"
view: +eor_quote_validation_logs {

  measure: total_validations_passed {
    type: sum
    label: "Sum validations passed"
    description: "Determines wheter validation is passed or not"
    group_label: "Total validations passed"
    sql: case when ${is_validation_passed} then 1 end ;;
  }

  measure: perc_validations_passed {
    type: number
    label: "% validations passed"
    description: "Determines wheter validation is passed or not"
    value_format_name: percent_0
    group_label: "% validations passed"
    sql: ${total_validations_passed} / ${count} ;;
  }

  measure: ai_task_1_passed {
    type: sum
    label: "Total AI task 1 passed"
    description: "Indicates if AI Validation Task with ID 1 passed. This tests if any possible name of company, investors, or partners is mentioned in the Job Scope."
    group_label: "Total validations passed"
    sql: case when is_ai_validation_task_1_passed then 1 end ;;
  }

  measure: perc_ai_task_1_passed {
    type: number
    label: "% AI task 1 passed"
    description: "Indicates if AI Validation Task with ID 1 passed. This tests if any possible name of company, investors, or partners is mentioned in the Job Scope."
    value_format_name: percent_0
    group_label: "% validations passed"
    sql: ${ai_task_1_passed} / ${count} ;;
  }

  measure: perc_ai_task_1_failed {
    type: number
    label: "% AI task 1 failed"
    description: "Indicates if AI Validation Task with ID 1 failed. This tests if any possible name of company, investors, or partners is mentioned in the Job Scope."
    value_format_name: percent_0
    group_label: "% validations failed"
    sql: 1 - (${ai_task_1_passed} / ${count}) ;;
  }

  measure: ai_task_2_passed {
    type: sum
    label: "Total AI task 2 passed"
    description: "Indicates if AI Validation Task with ID 2 passed. This tests if the Job Scope is a correct and relevant job description for the Job Title."
    group_label: "Total validations passed"
    sql: case when is_ai_validation_task_2_passed then 1 end ;;
  }

  measure: perc_ai_task_2_passed {
    type: number
    label: "% AI task 2 passed"
    description: "Indicates if AI Validation Task with ID 2 passed. This tests if the Job Scope is a correct and relevant job description for the Job Title."
    value_format_name: percent_0
    group_label: "% validations passed"
    sql: ${ai_task_2_passed} / ${count} ;;
  }

  measure: perc_ai_task_2_failed {
    type: number
    label: "% AI task 2 failed"
    description: "Indicates if AI Validation Task with ID 2 failed. This tests if the Job Scope is a correct and relevant job description for the Job Title."
    value_format_name: percent_0
    group_label: "% validations failed"
    sql: 1 - (${ai_task_2_passed} / ${count}) ;;
  }

  measure: ai_task_3_passed {
    type: sum
    label: "Total AI task 3 passed"
    description: "Indicates if AI Validation Task with ID 3 passed. This tests if the Job Scope contains the following:
      Seperate lists of requirements and responsibilities
      Motivation points
      Employee's education/qualifications/abilities
      How to treat others or the style in which to communicate with them
      Numerical KPIs
      Words: you, they, we
      Company general information such as company description or goals of the company"
    group_label: "Total validations passed"
    sql: case when is_ai_validation_task_3_passed then 1 end ;;
  }

  measure: perc_ai_task_3_passed {
    type: number
    label: "% AI task 3 passed"
    description: "Indicates if AI Validation Task with ID 3 passed. This tests if the Job Scope contains the following:
      Seperate lists of requirements and responsibilities
      Motivation points
      Employee's education/qualifications/abilities
      How to treat others or the style in which to communicate with them
      Numerical KPIs
      Words: you, they, we
      Company general information such as company description or goals of the company"
    value_format_name: percent_0
    group_label: "% validations passed"
    sql: ${ai_task_3_passed} / ${count} ;;
  }

  measure: perc_ai_task_3_failed {
    type: number
    label: "% AI task 3 failed"
    description: "Indicates if AI Validation Task with ID 3 failed. This tests if the Job Scope contains the following:
      Seperate lists of requirements and responsibilities
      Motivation points
      Employee's education/qualifications/abilities
      How to treat others or the style in which to communicate with them
      Numerical KPIs
      Words: you, they, we
      Company general information such as company description or goals of the company"
    value_format_name: percent_0
    group_label: "% validations failed"
    sql: 1 - (${ai_task_3_passed} / ${count}) ;;
  }

  measure: ai_task_4_passed {
    type: sum
    label: "Total AI task 4 passed"
    description: "Indicates if AI Validation Task with ID 4 passed. This tests if the Job Scope is too general/generic."
    group_label: "Total validations passed"
    sql: case when is_ai_validation_task_4_passed then 1 end ;;
  }

  measure: perc_ai_task_4_passed {
    type: number
    label: "% AI task 4 passed"
    description: "Indicates if AI Validation Task with ID 4 passed. This tests if the Job Scope is too general/generic."
    value_format_name: percent_0
    group_label: "% validations passed"
    sql: ${ai_task_4_passed} / ${count} ;;
  }

  measure: perc_ai_task_4_failed {
    type: number
    label: "% AI task 4 failed"
    description: "Indicates if AI Validation Task with ID 4 failed. This tests if the Job Scope is too general/generic."
    value_format_name: percent_0
    group_label: "% validations failed"
    sql: 1 - (${ai_task_4_passed} / ${count}) ;;
  }

  measure: ai_task_5_passed {
    type: sum
    label: "Total AI task 5 passed"
    description: "Indicates if AI Validation Task with ID 5 passed. This tests if the Job Scope contains any specific information on the following: Salary, work schedule, specific travel dates, information on budgeting, or information on holidays"
    group_label: "Total validations passed"
    sql: case when is_ai_validation_task_5_passed then 1 end ;;
  }

  measure: perc_ai_task_5_passed {
    type: number
    label: "% AI task 5 passed"
    description: "Indicates if AI Validation Task with ID 5 passed. This tests if the Job Scope contains any specific information on the following: Salary, work schedule, specific travel dates, information on budgeting, or information on holidays"
    value_format_name: percent_0
    group_label: "% validations passed"
    sql: ${ai_task_5_passed} / ${count} ;;
  }

  measure: perc_ai_task_5_failed {
    type: number
    label: "% AI task 5 failed"
    description: "Indicates if AI Validation Task with ID 5 failed. This tests if the Job Scope contains any specific information on the following: Salary, work schedule, specific travel dates, information on budgeting, or information on holidays"
    value_format_name: percent_0
    group_label: "% validations failed"
    sql: 1 - (${ai_task_5_passed} / ${count}) ;;
  }

  measure: ai_task_6_passed {
    type: sum
    label: "Total AI task 6 passed"
    description: "Indicates if AI Validation Task with ID 38 passed. This tests if the Job Scope contains the company acronym."
    group_label: "Total validations passed"
    sql: case when ${is_ai_validation_task_38_passed} then 1 end ;;
  }

  measure: perc_ai_task_6_passed {
    type: number
    label: "% AI task 6 passed"
    description: "Indicates if AI Validation Task with ID 38 passed. This tests if the Job Scope contains the company acronym."
    value_format_name: percent_0
    group_label: "% validations passed"
    sql: ${ai_task_6_passed} / ${count} ;;
  }

  measure: perc_ai_task_6_failed {
    type: number
    label: "% AI task 6 failed"
    description: "Indicates if AI Validation Task with ID 38 failed. This tests if the Job Scope contains the company acronym."
    value_format_name: percent_0
    group_label: "% validations failed"
    sql: 1 - (${ai_task_6_passed} / ${count}) ;;
  }

  measure: static_task_1_passed {
    type: sum
    label: "Total Static validation 1 passed"
    description: "Indicates if Static Validation Task checking if the job title contains the employee's name passed"
    group_label: "Total validations passed"
    sql: case when ${is_static_validation_task_scope_contains_names_passed} then 1 end ;;
  }

  measure: perc_static_task_1_passed {
    type: number
    label: "% Static validation 1 passed"
    description: "Indicates if Static Validation Task checking if the job title contains the employee's name passed"
    value_format_name: percent_0
    group_label: "% validations passed"
    sql: ${static_task_1_passed} / ${count} ;;
  }

  measure: perc_static_task_1_failed {
    type: number
    label: "% Static validation 1 failed"
    description: "Indicates if Static Validation Task checking if the job title contains the employee's name failed"
    value_format_name: percent_0
    group_label: "% validations failed"
    sql: 1 - (${static_task_1_passed} / ${count}) ;;
  }

  measure: static_task_2_passed {
    type: sum
    label: "Total Static validation 2 passed"
    description: "Indicates if Static Validation Task checking if the job scope is too short passed"
    group_label: "Total validations passed"
    sql: case when ${is_static_validation_task_scope_too_short_passed} then 1 end ;;
  }

  measure: perc_static_task_2_passed {
    type: number
    label: "% Static validation 2 passed"
    description: "Indicates if Static Validation Task checking if the job scope is too short passed"
    value_format_name: percent_0
    group_label: "% validations passed"
    sql: ${static_task_2_passed} / ${count} ;;
  }

  measure: perc_static_task_2_failed {
    type: number
    label: "% Static validation 2 failed"
    description: "Indicates if Static Validation Task checking if the job scope is too short passed"
    value_format_name: percent_0
    group_label: "% validations failed"
    sql: 1 - (${static_task_2_passed} / ${count}) ;;
  }

  measure: static_task_3_passed {
    type: sum
    label: "Total Static validation 3 passed"
    description: "Indicates if Static Validation Task checking if the job scope contains names passed"
    group_label: "Total validations passed"
    sql: case when ${is_static_validation_task_title_contains_employee_name_passed} then 1 end ;;
  }

  measure: perc_static_task_3_passed {
    type: number
    label: "% Static validation 3 passed"
    description: "Indicates if Static Validation Task checking if the job scope contains names passed"
    value_format_name: percent_0
    group_label: "% validations passed"
    sql: ${static_task_3_passed} / ${count} ;;
  }

  measure: perc_static_task_3_failed {
    type: number
    label: "% Static validation 3 failed"
    description: "Indicates if Static Validation Task checking if the job scope contains names passed"
    value_format_name: percent_0
    group_label: "% validations failed"
    sql: 1 - (${static_task_3_passed} / ${count}) ;;
  }

}

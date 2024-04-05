view: eor_quote_validation_logs {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.eor_quote_validation_logs
    -- if prod -- analytics.dbt_eor.eor_quote_validation_logs
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:03/05/24;;
## Updated date:03/05/24;;
## Description:'';;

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

  dimension: eor_quote_validation_log_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.eor_quote_validation_log_id ;;
    description: "Unique key of the quote validation log."
    group_label: "2) Quote details"
  }

  dimension: client_profile_id {
    type: number
    sql: ${TABLE}.client_profile_id ;;
    description: "Reference to client user who ran the validation"
    group_label: "1) Organization details"
  }

  dimension: client_organization_id {
    type: number
    sql: ${TABLE}.client_organization_id ;;
    description: "Reference to organization of the client"
    group_label: "1) Organization details"
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}.eor_contract_id ;;
    description: "Reference to EOR contract that is created after the validation"
    group_label: "2) Quote details"
  }

  dimension: job_scope {
    type: string
    sql: ${TABLE}.job_scope ;;
    description: "Job scope that is validated"
    group_label: "2) Quote details"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Job title that is validated"
    group_label: "2) Quote details"
  }

  dimension: client_legal_entity_name {
    type: string
    sql: ${TABLE}.client_legal_entity_name ;;
    description: "Name of client legal entity"
    group_label: "1) Organization details"
  }

  dimension: client_organization_name {
    type: string
    sql: ${TABLE}.client_organization_name ;;
    description: "Name of client organization"
    group_label: "1) Organization details"
  }

  dimension: employee_name {
    type: string
    sql: ${TABLE}.employee_name ;;
    description: "Name of employee"
    group_label: "2) Quote details"
  }

  dimension: eor_name {
    type: string
    hidden: yes
    sql: ${TABLE}.eor_name ;;
    description: "Name of Employer of Record"
    group_label: "2) Quote details"
  }

  dimension: is_validation_passed {
    type: yesno
    sql: ${TABLE}.is_validation_passed ;;
    description: "Determines wheter validation is passed or not"
  }

  dimension: is_static_validation_task_title_contains_employee_name_passed {
    type: yesno
    sql: ${TABLE}.is_static_validation_task_title_contains_employee_name_passed ;;
    label: "Is Static task 1 passed"
    description: "Indicates if Static Validation Task checking if the job title contains the employee's name passed"
    group_label: "3) Static validations"
  }

  dimension: is_static_validation_task_scope_too_short_passed {
    type: yesno
    sql: ${TABLE}.is_static_validation_task_scope_too_short_passed ;;
    label: "Is Static task 2 passed"
    description: "Indicates if Static Validation Task checking if the job scope is too short passed"
    group_label: "3) Static validations"
  }

  dimension: is_static_validation_task_scope_contains_names_passed {
    type: yesno
    sql: ${TABLE}.is_static_validation_task_scope_contains_names_passed ;;
    label: "Is Static task 3 passed"
    description: "Indicates if Static Validation Task checking if the job scope contains names passed"
    group_label: "3) Static validations"
  }

  dimension: is_ai_validation_task_1_passed {
    type: yesno
    sql: ${TABLE}.is_ai_validation_task_1_passed ;;
    label: "Is AI task 1 passed"
    description: "Indicates if AI Validation Task with ID 1 passed.
    This tests if any possible name of company, investors, or partners is mentioned in the Job Scope."
    group_label: "4) AI validations"
  }

  dimension: is_ai_validation_task_2_passed {
    type: yesno
    sql: ${TABLE}.is_ai_validation_task_2_passed ;;
    label: "Is AI task 2 passed"
    description: "Indicates if AI Validation Task with ID 2 passed.
    This tests if the Job Scope is a correct and relevant job description for the Job Title."
    group_label: "4) AI validations"
  }

  dimension: is_ai_validation_task_3_passed {
    type: yesno
    sql: ${TABLE}.is_ai_validation_task_3_passed ;;
    label: "Is AI task 3 passed"
    description: "Indicates if AI Validation Task with ID 3 passed.
    This tests if the Job Scope contains the following:
    - Seperate lists of requirements and responsibilities
    - Motivation points
    - Employee's education/qualifications/abilities
    - How to treat others or the style in which to communicate with them
    - Numerical KPIs
    - Words: you, they, we
    - Company general information such as company description or goals of the company"
    group_label: "4) AI validations"
  }

  dimension: is_ai_validation_task_4_passed {
    type: yesno
    sql: ${TABLE}.is_ai_validation_task_4_passed ;;
    label: "Is AI task 4 passed"
    description: "Indicates if AI Validation Task with ID 4 passed.
    This tests if the Job Scope is too general/generic."
    group_label: "4) AI validations"
  }

  dimension: is_ai_validation_task_5_passed {
    type: yesno
    sql: ${TABLE}.is_ai_validation_task_5_passed ;;
    label: "Is AI task 5 passed"
    description: "Indicates if AI Validation Task with ID 5 passed.
    This tests if the Job Scope contains any specific information on the following:
    Salary, work schedule, specific travel dates, information on budgeting, or information on holidays"
    group_label: "4) AI validations"
  }

  dimension: is_ai_validation_task_38_passed {
    type: yesno
    sql: ${TABLE}.is_ai_validation_task_38_passed ;;
    label: "Is AI task 6 passed"
    description: "Indicates if AI Validation Task with ID 38 passed.
    This tests if the Job Scope contains the company acronym."
    group_label: "4) AI validations"
  }

  dimension: is_expired {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_expired ;;
    description: "Indicates if the log is expired, i.e. removed from Production data"
  }

  dimension_group: expires_at {
    type: time
    hidden: yes
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.expires_at ;;
    description: "When the data expires, i.e. is removed from Production data"
    group_label: "Expires at"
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
    description: "Creation timestamp"
    group_label: "Created at"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Update timestamp"
    group_label: "Updated at"
  }

  dimension: logs {
    type: string
    hidden: yes
    sql: ${TABLE}.logs ;;
    description: "Validation logs. JSON containing data, error messages, results, and other important info for each existing validation prompt."
  }

  dimension: concat {
    type: string
    sql: concat(${client_profile_id}, ${employee_name}, ${created_at_date}) ;;
    group_label: "2) Quote details"
    description: "Concatenated field."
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


view: eor_quote_validation_logs_cte {
  derived_table: {
    sql:
      SELECT
        concat(client_profile_id,employee_name,to_date(created_at)) as concat,
        COUNT(*) AS frequency
      FROM analytics.dbt_eor.eor_quote_validation_logs
      GROUP BY 1 ;;
  }

  dimension: concat {
    type: string
    hidden: yes
    sql: ${TABLE}.concat ;;
    description: "Concatenated field"
  }

  dimension: frequency {
    type: number
    sql: ${TABLE}.frequency ;;
    description: "Count of times that the combination of client profile ID, employee name and date occurs."
  }
}

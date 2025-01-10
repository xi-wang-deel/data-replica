view: attribute_test {
  
  sql_table_name:
  -- if dev -- dev_people_analytics.dbt_employees.dim_deel_employees_hris
  -- if prod -- people_analytics.dbt_employees.dim_deel_employees_hris
  ;;
  
  dimension: profile_access {
    type: yesno
    sql: ${work_email} = '{{ _user_attributes["email"] }}'
      ;;
  }
  dimension: worker_id {
    type: number
    value_format_name: id
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the hris profile"
  }
  dimension: preferred_name {
    type: string
    sql: ${TABLE}.preferred_name ;;
    description: "Employee preferred name"
  }
  dimension: work_email {
    type: string
    sql: ${TABLE}.work_email ;;
    description: "User work email"
  }
  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Employment job title"
  }
  dimension_group: start {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year,
      day_of_week,
      day_of_month
    ]
    sql: ${TABLE}.start_date ;;
    description: "Start date of the person linked to the hris profile"
  }
  dimension_group: termination_end{
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.termination_end_date ;;
    description: "Actual end date associated with the termination object for the contract"
  }
  dimension_group: completion {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.completion_date ;;
    description: "Date when the employment finishes"
  }
  dimension: estimated_usd_base_annual_compensation {
    type: number
    sql: ${TABLE}.estimated_usd_base_annual_compensation ;;
    description: ""
    value_format_name: usd
  }
  dimension: target_commission_amount_estimated_usd {
    type: number
    sql: ${TABLE}.target_commission_amount_estimated_usd ;;
    description: ""
    value_format_name: usd
  }
  dimension: target_bonus_annual_amount_estimated_usd {
    type: number
    sql: ${TABLE}.target_bonus_annual_amount_estimated_usd ;;
    description: ""
    value_format_name: usd
  }
  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "The worker department"
  }
  dimension: manager_preferred_name {
    type: string
    sql: ${TABLE}.manager_preferred_name ;;
    description: "The preferred name of the worker manager"
  }
  dimension: ote_usd {
    type: number
    sql: coalesce(${target_bonus_annual_amount_estimated_usd},0) + coalesce(${target_commission_amount_estimated_usd},0) + coalesce(${estimated_usd_base_annual_compensation},0) ;;
    value_format_name: usd
  }
  dimension: manager_route {
    type: string
    sql: ${TABLE}.manager_route ;;
  }
  dimension: manager_work_email {
    type: string
    sql: ${TABLE}.manager_work_email ;;
  }
  
  
  parameter: enable_manager_filter {
    type: yesno
    default_value: "Yes"
    label: "Enable Manager Route Filter"
    description: "Backend control for manager route filtering"
    hidden: yes
  }
  
  parameter: enable_manager_filter_str {
    label: "Only Managers or Own Access"
    type: string
    allowed_value: { value: "Yes" }
    allowed_value: { value: "No" }
    default_value: "Yes"
  }

}

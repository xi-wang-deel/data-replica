 view: fact_employee_contracts_monthly {
  sql_table_name:
   -- if dev -- dev_people_analytics.dbt_employees.fact_employee_contracts_monthly
   -- if prod -- people_analytics.dbt_employees.fact_employee_contracts_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ELIJAH_EVANS' ;;
## Created date:05/30/24;;
## Updated date:05/30/24;;
## Description:None;;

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

  dimension_group: month {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.month ;;
    description: ""
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: ""
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: ""
  }

  dimension: client_profile_id {
    type: number
    sql: ${TABLE}.client_profile_id ;;
    description: ""
  }

  dimension: client_legal_entity_id {
    type: number
    sql: ${TABLE}.client_legal_entity_id ;;
    description: ""
  }

  dimension: contractor_profile_id {
    type: number
    sql: ${TABLE}.contractor_profile_id ;;
    description: ""
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: ""
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: ""
  }

  dimension: contract_type_group {
    type: string
    sql: ${TABLE}.contract_type_group ;;
    description: ""
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: ""
  }

  dimension: compensation_rate {
    type: number
    sql: ${TABLE}.compensation_rate ;;
    description: ""
  }

  dimension: annualized_compensation_estimated {
    type: number
    sql: ${TABLE}.annualized_compensation_estimated ;;
    description: ""
  }

  dimension: compensation_rate_usd {
    type: number
    sql: ${TABLE}.compensation_rate_usd ;;
    description: ""
  }

  dimension: annualized_compensation_estimated_usd {
    type: number
    sql: ${TABLE}.annualized_compensation_estimated_usd ;;
    description: ""
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}.is_active ;;
    description: ""
  }

  dimension_group: activated_at {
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
    sql: ${TABLE}.activated_at ;;
    description: ""
  }

  dimension_group: deactivated_at {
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
    sql: ${TABLE}.deactivated_at ;;
    description: ""
  }

  dimension_group: termination_end_date {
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
    sql: ${TABLE}.termination_end_date ;;
    description: ""
  }

  dimension: was_terminated_this_month {
    type: yesno
    sql: ${TABLE}.was_terminated_this_month ;;
    description: ""
  }

  dimension: was_job_title_changed {
    type: yesno
    sql: ${TABLE}.was_job_title_changed ;;
    description: ""
  }

  dimension: last_month_job_title {
    type: string
    sql: ${TABLE}.last_month_job_title ;;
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

  measure: count_active_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
  }

  measure: count_terminated_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
    filters: [was_terminated_this_month: "yes"]
  }

  measure: turnover_rate {
    type: number
    sql: ${count_terminated_contracts} / ${count_active_contracts} ;;
    value_format_name: percent_2
  }

#}

}

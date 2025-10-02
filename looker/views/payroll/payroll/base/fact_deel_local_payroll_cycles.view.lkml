view: fact_deel_local_payroll_cycles {
label: "fact_deel_local_payroll_cycles"
sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_deel_local_payroll_cycles
   -- if prod -- analytics.payroll.fact_deel_local_payroll_cycles
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Joao Ducatti ;;
## Created date: 10/01/25;;
## Updated date: 10/01/25;;
## Description: Fact model with aggregated metrics for payroll cycle from provider system;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_run_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_run_id ;;
    description: "The ID of payroll cycle in the provider system"
  }

  dimension: is_cycle_automated {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_cycle_automated ;;
    description: "TRUE if the cycle has all inputs with source API"
  }

  dimension_group: first_input_timestamp {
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
    sql: ${TABLE}.first_input_timestamp ;;
    description: "The first timestamp of the cycle"
  }

  dimension_group: last_input_timestamp {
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
    sql: ${TABLE}.last_input_timestamp ;;
    description: "The last timestamp of the cycle"
  }

#}


##################
#----MEASURES----#
##################

#{

  measure: count_inputs {
    type: sum
    sql: ${TABLE}.count_inputs ;;
    description: "Number of inputs"
  }

  measure: count_screen_inputs {
    type: sum
    sql: ${TABLE}.count_screen_inputs ;;
    description: "Number of inputs with source SCREEN"
  }

  measure: count_api_inputs {
    type: sum
    sql: ${TABLE}.count_api_inputs ;;
    description: "Number of inputs with source API"
  }

  measure: count_upload_inputs {
    type: sum
    sql: ${TABLE}.count_upload_inputs ;;
    description: "Number of inputs with source UPLOADS"
  }

  measure: delta_first_last_timestamp_days {
    type: sum
    sql: ${TABLE}.delta_first_last_timestamp_days ;;
    description: "The number of days between the first input timestamp and last input timestamp"
  }

  measure: count_cycles {
    type: count_distinct
    description: "Number of cycles"
    sql: ${TABLE}.payroll_run_id  ;;
  }

#}

}

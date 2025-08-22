view: fact_global_ledger_logs {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_global_ledger_logs
   -- if prod -- analytics.payroll.fact_global_ledger_logs
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:19/08/2025;;
## Updated date:08/19/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Primary key"
  }

  dimension: global_ledger_log_id {
    type: string
    sql: ${TABLE}.global_ledger_log_id ;;
    description: "Global ledger log id"
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Entity ID"
  }

  dimension: global_ledger_report_template_id {
    type: string
    sql: ${TABLE}.global_ledger_report_template_id ;;
    description: "GL report template id"
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Payroll event id"
  }

  dimension: global_ledger_report_key {
    type: string
    sql: ${TABLE}.global_ledger_report_key ;;
    description: "The unique combination of the cycle and the global ledger template"
  }

  dimension: global_ledger_log_type {
    type: string
    sql: ${TABLE}.global_ledger_log_type ;;
    description: "The type of the log. E.g, 'CONSOLIDATED'"
  }

  dimension: run_mode {
    type: string
    sql: ${TABLE}.run_mode ;;
    description: "Run mode. E.g, 'GENERATED'"
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Source. E.g, 'MANUAL'"
  }

  dimension: log_status {
    type: string
    sql: ${TABLE}.log_status ;;
    description: "The status of the run. E.g, 'FAILED'"
  }

  dimension: detail_reason {
    type: string
    sql: ${TABLE}.detail_reason ;;
    description: "Reason if the status = FAILED"
  }

  dimension: detail_reasoning {
    type: string
    sql: ${TABLE}.detail_reasoning ;;
    description: "The reason details"
  }

  dimension: log_attempt {
    type: number
    sql: ${TABLE}.log_attempt ;;
    description: "The rank of the log attempt"
  }

  dimension: is_successfully_generated_on_1st_attempt {
    type: yesno
    sql: ${TABLE}.is_successfully_generated_on_1st_attempt ;;
    description: "TRUE if the run was successfully generated on the first attempt"
  }

  dimension: is_failed_generated_on_1st_attempt {
    type: yesno
    sql: ${TABLE}.is_failed_generated_on_1st_attempt ;;
    description: "TRUE if the first attempt of the global report failed"
  }

  dimension: is_successfully_generated {
    type: yesno
    sql: ${TABLE}.is_successfully_generated ;;
    description: "TRUE if the run was successfully generated"
  }

  dimension_group: log_created {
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
    sql: ${TABLE}.log_created_at ;;
    description: "Log created at timestamp"
  }

  dimension_group: log_updated {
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
    sql: ${TABLE}.log_updated_at ;;
    description: "Log updated at timestamp"
  }

##################
#--- MEASURES ---#
##################

 measure: count_reports_failed_first_generation_attempt {
  type: count_distinct
  sql: ${global_ledger_log_id} ;;
  filters: [is_failed_generated_on_1st_attempt: "yes"]
  description: "Count distinct reports where first generation attempt of the report failed"
  drill_fields: [global_ledger_log_id, payroll_event_id, global_ledger_report_template_id,log_created_date, detail_reason, detail_reasoning]
  }

  measure: count_reports_successful_first_generation_attempt {
    type: count_distinct
    sql: ${global_ledger_log_id} ;;
    filters: [is_successfully_generated_on_1st_attempt: "yes"]
    description: "Count distinct reports where first generation attempt of the report was successful"
    drill_fields: [global_ledger_log_id, payroll_event_id, global_ledger_report_template_id, log_created_date]
  }

  measure: count_distinct_reports {
    type: count_distinct
    sql: ${global_ledger_report_key} ;;
    description: "Count distinct reports by cycle and template id"
  }

  measure: count_gl_unbalance_attempts {
    type: count_distinct
    sql: ${global_ledger_log_id} ;;
    description: "Count distinct attempts that failed due to unbalancing issues"
    filters: [detail_reason: "TOTAL_DEBIT_AND_CREDIT_DO_NOT_MATCH"]
    drill_fields: [global_ledger_log_id, payroll_event_id, global_ledger_report_template_id, log_attempt, detail_reasoning]
  }

  measure: count_gl_attempts {
    type: count_distinct
    sql: ${global_ledger_log_id} ;;
    description: "Count distinct attempts in total"
    drill_fields: [global_ledger_log_id, payroll_event_id, global_ledger_report_template_id, log_attempt, detail_reason, detail_reasoning]
  }

  measure: count_gl_attempts_failed_generation {
    type: count_distinct
    sql: ${global_ledger_log_id} ;;
    description: "Count distinct attempts that failed in generation"
    filters: [log_status: "FAILED", run_mode: "GENERATED"]
    drill_fields: [global_ledger_log_id, payroll_event_id, global_ledger_report_template_id, log_attempt, detail_reason, detail_reasoning]
  }

  measure: count_gl_attempts_generation {
    type: count_distinct
    sql: ${global_ledger_log_id} ;;
    description: "Count distinct attempts in generated runmode total"
    filters: [run_mode: "GENERATED"]
    drill_fields: [global_ledger_log_id, payroll_event_id, global_ledger_report_template_id, log_attempt, detail_reason, detail_reasoning]
  }


#}

}

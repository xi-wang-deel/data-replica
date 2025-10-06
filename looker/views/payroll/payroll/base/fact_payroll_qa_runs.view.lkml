view: fact_payroll_qa_runs {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_payroll_qa_runs
   -- if prod -- analytics.payroll.fact_payroll_qa_runs
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:12/08/2025;;
## Updated date:08/12/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_qa_run_id {
    type: string
    sql: ${TABLE}.payroll_qa_run_id ;;
    primary_key: yes
    description: "Primary key"
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Payroll event ID"
  }

  dimension: public_id {
    type: string
    sql: ${TABLE}.public_id ;;
    description: "Public ID"
  }

  dimension: overruled_flags_count {
    type: number
    sql: ${TABLE}.overruled_flags_count ;;
    description: "Overruled flags count"
  }

  dimension: solved_flags_count {
    type: number
    sql: ${TABLE}.solved_flags_count ;;
    description: "Solved flags count"
  }

  dimension: last_report_flags_count {
    type: number
    sql: ${TABLE}.last_report_flags_count ;;
    description: "Last report flags count"
  }

  dimension: pending_flags_count {
    type: number
    sql: ${TABLE}.pending_flags_count ;;
    description: "Pending flags count"
  }

  dimension: fixed_flags_count {
    type: number
    sql: ${TABLE}.fixed_flags_count ;;
    description: "Fixed flags count"
  }

  dimension: qa_type {
    type: string
    sql: ${TABLE}.qa_type ;;
    description: "QA type"
  }

  dimension: aggregator_alias {
    type: string
    sql: ${TABLE}.aggregator_alias ;;
    description: "Aggregator alias"
  }

  dimension: has_qa_pickedup_0_amount_total {
    type: yesno
    sql: ${TABLE}.has_qa_pickedup_0_amount_total ;;
    description: "Cases where QA picked up 0 amount (total)"
  }

  dimension: has_qa_pickedup_0_amount_overruled {
    type: yesno
    sql: ${TABLE}.has_qa_pickedup_0_amount_overruled ;;
    description: "Cases where QA picked up 0 amount (overruled)"
  }

  dimension_group: created {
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
    description: "QA runs created at"
  }

  dimension_group: updated {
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
    description: "QA runs updated at"
  }

  dimension: flag_type {
    type: string
    group_label: "Flag Information"
    sql: ${payroll_qa_flags.flag_type} ;;
    description: "Type of the flag"
  }

  dimension: flag_status {
    type: string
    group_label: "Flag Information"
    sql: ${payroll_qa_flags.flag_status} ;;
    description: "Status of the flag"
  }

#####################
#       MEASURES    #
#####################


  measure: count_case_qa_pickedup_0ornegative_amount {
    type: count_distinct
    sql: ${payroll_qa_run_id} ;;
    filters: [flag_type: "zero_or_negative_amount_row_in_dlr", qa_type: "deel_liabilities_report"]
    description: "Count cases when qa picked 0 or negative amount total"
    drill_fields: [payroll_event_id, created_date, flag_status, flag_type]
  }

  measure: count_case_qa_pickedup_0ornegative_amount_overruled {
    type: count_distinct
    sql: ${payroll_qa_run_id} ;;
    filters: [flag_type: "zero_or_negative_amount_row_in_dlr", qa_type: "deel_liabilities_report", flag_status: "overruled"]
    description: "Count cases when qa picked 0 or negative amount overruled"
    drill_fields: [payroll_event_id, created_date, flag_status, flag_type]
  }
#}

}

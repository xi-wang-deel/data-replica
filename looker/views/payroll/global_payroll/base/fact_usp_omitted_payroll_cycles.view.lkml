view: fact_usp_omitted_payroll_cycles {
  label: "fact_usp_omitted_payroll_cycles"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_usp_omitted_payroll_cycles
   -- if prod -- analytics.payroll.fact_usp_omitted_payroll_cycles
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:09/15/2025;;
## Updated date:09/16/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "PK"
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: ""
  }

  dimension: payroll_tax_report_job_id {
    type: string
    sql: ${TABLE}.payroll_tax_report_job_id ;;
    description: "PK"
  }

  dimension: payroll_event_type {
    type: string
    sql: ${TABLE}.payroll_event_type ;;
    description: "Indicates the type of payroll event"
  }

  dimension: cycle_action_state {
    type: string
    sql: ${TABLE}.cycle_action_state ;;
    description: "The state of payroll event that is reflected to GP clients"
  }

  dimension: omission_reason {
    type: string
    sql: ${TABLE}.omission_reason ;;
    description: ""
  }

  dimension: vendor {
    type: string
    sql: ${TABLE}.vendor ;;
    description: "Job vendor"
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: ""
  }

  dimension_group: effective_pay {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.effective_pay_date ;;
    description: ""
  }

  dimension_group: skipped {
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
    sql: ${TABLE}.skipped_at ;;
    description: ""
  }

  dimension_group: reported {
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
    sql: ${TABLE}.reported_at ;;
    description: "Job reported at timestamp"
  }

#}

}

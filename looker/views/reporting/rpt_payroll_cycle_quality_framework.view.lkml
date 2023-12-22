view: rpt_payroll_cycle_quality_framework {
  label: "payroll"
  sql_table_name: dbt_payroll.rpt_payroll_cycle_quality_framework ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:12/21/2023;;
## Updated date:12/21/23;;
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

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Unique key"
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: ""
  }

  dimension_group: cycle_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: datetime
    sql: ${TABLE}.cycle_start_date ;;
    description: "Start date of payroll cycle"
  }

  dimension_group: cycle_end {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    sql: ${TABLE}.cycle_end_date ;;
    description: "End date of payroll cycle"
  }

  dimension: was_cycle_ontime {
    type: yesno
    sql: ${TABLE}.was_cycle_ontime ;;
    description: ""
  }

  dimension: was_cycle_accurate {
    type: yesno
    sql: ${TABLE}.was_cycle_accurate ;;
    description: ""
  }

  dimension: has_customer_contact {
    type: yesno
    sql: ${TABLE}.has_customer_contact ;;
    description: ""
  }

  dimension: key_driver {
    type: string
    sql: ${TABLE}.key_driver ;;
    description: ""
  }

  dimension: ontime_status {
    type: string
    sql: ${TABLE}.ontime_status ;;
    description: ""
  }

  dimension: accuracy_status {
    type: string
    sql: ${TABLE}.accuracy_status ;;
    description: ""
  }

  dimension: customer_contact_topic {
    type: string
    sql: ${TABLE}.customer_contact_topic ;;
    description: ""
  }

  dimension: contacted_root_cause {
    type: string
    sql: ${TABLE}.contacted_root_cause ;;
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

  measure: count_payslips {
    type: sum
    sql: ${TABLE}.count_payslips ;;
    description: ""
  }

  measure: count_payslips_published_on_time {
    type: sum
    sql: ${TABLE}.count_payslips_published_on_time ;;
    description: ""
  }

  measure: entity_tenure_days {
    type: sum
    sql: ${TABLE}.entity_tenure_days ;;
    description: ""
  }

  measure: total_payroll_packages {
    type: sum
    sql: ${TABLE}.total_payroll_packages ;;
    description: ""
  }

  measure: count_corrected_payroll_packages {
    type: sum
    sql: ${TABLE}.count_corrected_payroll_packages ;;
    description: ""
  }

  measure: days_to_process_payroll {
    type: sum
    sql: ${TABLE}.days_to_process_payroll ;;
    description: ""
  }

#}

}

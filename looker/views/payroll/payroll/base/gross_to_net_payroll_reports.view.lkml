view: gross_to_net_payroll_reports {
  label: "Gross to Net Reports"
  sql_table_name:
    -- if dev -- dev_analytics.payroll.gross_to_net_payroll_reports
    -- if prod -- analytics.payroll.gross_to_net_payroll_reports
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 20-Dec-2023;;
## Updated date: 20-Dec-2023;;
## Description: 'Looker View with Gross to Net (G2N) report data for each payroll cycle';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      g2n_report_id,
      payroll_event_external_id,
      client_legal_entity_id,
      has_blocking_errors,
      deleted_at_date
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: g2n_report_id {
    primary_key: yes
    group_label: "ID"
    type: string
    sql: ${TABLE}.g2n_report_id ;;
    description: "Unique key for each row. It is the ID for each report. Payroll cycle can have mutiples G2N ID since it is possible for a G2N to have blocking errors and not be the final payroll cycle G2N"
  }

  dimension: client_legal_entity_id {
    type: string
    group_label: "ID"
    sql: ${TABLE}.client_legal_entity_id ;;
    description: "Entity ID"
  }

  dimension: payroll_event_external_id {
    type: string
    group_label: "ID"
    sql: ${TABLE}.payroll_event_external_id ;;
    description: "Payroll cycle ID"
  }

  dimension: icp_country_id {
    type: string
    group_label: "ID"
    sql: ${TABLE}.icp_country_id ;;
    description: ""
  }

  dimension: updater_id {
    type: string
    group_label: "ID"
    sql: ${TABLE}.updater_id ;;
    description: ""
  }

  dimension: total_cost {
    label: "Employer Cost"
    hidden: yes
    group_label: "G2N Information"
    type: number
    sql: ${TABLE}.employer_cost ;;
    description: "G2N Employer cost"
  }

  dimension: number_of_validations {
    type: number
    group_label: "G2N Information"
    sql: ${TABLE}.number_of_validations ;;
    description: ""
  }

  dimension: net_salaries {
    type: number
    group_label: "G2N Information"
    hidden: yes
    sql: ${TABLE}.net_salaries ;;
    description: ""
  }

  dimension: liabilities {
    type: number
    group_label: "G2N Information"
    hidden: yes
    sql: ${TABLE}.liabilities ;;
    description: ""
  }

  dimension: total_paid_through_deel {
    type: number
    group_label: "G2N Information"
    hidden: yes
    sql: ${TABLE}.total_paid_through_deel ;;
    description: ""
  }

  dimension: total_employees {
    label: "G2N Total Employees"
    type: number
    group_label: "G2N Information"
    hidden: yes
    sql: ${TABLE}.g2n_total_employees ;;
    description: "Number of contracts present in the G2N report"
  }

  dimension: number_of_errors {
    type: number
    group_label: "G2N Information"
    sql: ${TABLE}.number_of_errors ;;
    description: ""
  }

  dimension: has_blocking_errors {
    type: yesno
    group_label: "G2N Information"
    sql: ${TABLE}.has_blocking_errors ;;
    description: "TRUE if the G2N it is blocked due to errors. When a G2N has blocking error, another G2N is created for the same payroll cycle"
  }

  dimension_group: work_cycle_start {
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
    sql: ${TABLE}.work_cycle_start ;;
    description: "Payroll cycle start date"
  }

  dimension_group: work_cycle_end {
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
    sql: ${TABLE}.work_cycle_end ;;
    description: "Payroll cycle end date"
  }

  dimension_group: pay_date {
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
    sql: ${TABLE}.pay_date ;;
    description: "Payroll cycle pay date"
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
    sql: ${TABLE}.g2n_created_at ;;
    description: "Date field when G2N was created"
  }

  dimension_group: deleted_at {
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
    sql: ${TABLE}.g2n_deleted_at ;;
    description: "Date field when G2N was deleted "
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
    sql: ${TABLE}.g2n_updated_at ;;
    description: "Date field when G2N was updated"
  }

  dimension: g2n_sequent_number {
    type: number
    group_label: "G2N Information"
    sql: ${TABLE}.g2n_sequent_number ;;
    description: "Sequent number of the G2N report"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    label: "Count total G2N"
    hidden: no
    type: count
    description: "Count of total G2N report created regardless of whether g2n has been blocked by errors or deleted"
    drill_fields: [detail*]
  }

#}

}

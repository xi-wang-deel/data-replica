view: rpt_payroll_complexity_by_entity {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.rpt_payroll.rpt_payroll_complexity_by_entity
   -- if prod -- analytics.rpt_payroll.rpt_payroll_complexity_by_entity
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:07/30/2025;;
## Updated date:07/30/25;;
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
    description: "Primary key"
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: "Unique ID of the legal entity that is linked to the assignment"
  }

  dimension_group: activity {
    type: time
    datatype: datetime
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.activity_month  ;;
    description: "The month of the legal entity was active"
  }

  dimension: count_starter_leaver {
    type: number
    sql: ${TABLE}.count_starter_leaver ;;
    description: "The count of starters and leavers in the month of the legal entity"
  }

  dimension: count_contracts_month {
    type: number
    sql: ${TABLE}.count_contracts_month ;;
    description: "The count of total active contracts in the month"
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Identify the entity running the payroll event"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "FK for dim organization models. It is the organization ID which could contains multiples entities ID"
  }

  dimension: cycle_type {
    type: string
    sql: ${TABLE}.cycle_type ;;
    description: "Indicates the type of payroll event"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "The name of entity"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "Country code for where entity is based"
  }

  dimension: payment_method {
    type: string
    sql: ${TABLE}.payment_method ;;
    description: "Defines whether payroll is paid through Deel or not"
  }

  dimension: deliverables_points {
    type: number
    sql: ${TABLE}.deliverables_points ;;
    description: "The deliverables point metric"
  }

  dimension: frequency_points {
    type: number
    sql: ${TABLE}.frequency_points ;;
    description: "The frequency point metric"
  }

  dimension: tenure_complexity_points {
    type: number
    sql: ${TABLE}.tenure_complexity_points ;;
    description: "The tenure complexity metric"
  }

  dimension: third_party_points {
    type: number
    sql: ${TABLE}.third_party_points ;;
    description: "The third party metric"
  }

  dimension: count_off_cycles {
    type: number
    sql: ${TABLE}.count_off_cycles ;;
    description: "The count of off cycles in the month of the legal entity"
  }

  dimension: count_payslips_per_prm {
    type: number
    sql: ${TABLE}.count_payslips_per_prm ;;
    description: "The count of payslips per PRM of that legal entity in the month"
  }

  dimension: count_cycles_per_prm {
    type: number
    sql: ${TABLE}.count_cycles_per_prm ;;
    description: "The count of all cycles in the month of the legal entity devided the total number PRMs"
  }

  dimension: assigned_email_list {
    type: string
    sql: ${TABLE}.assigned_email_list ;;
    description: "The list of all assigned PRMs"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: avg_starter_leaver_count {
    type: average
    sql: ${count_starter_leaver} ;;
    value_format: "0.00"
    description: "The average of monthly starter and leaver count"
    drill_fields: [activity_month, count_starter_leaver]
  }

  measure: avg_contracts_count {
    type: average
    sql: ${count_contracts_month} ;;
    value_format: "0.00"
    description: "The average of monthly contracts count"
    drill_fields: [activity_month, count_contracts_month]
  }

  measure: avg_offcycles_count {
    type: average
    sql: ${count_off_cycles} ;;
    value_format: "0.00"
    description: "The average of monthly offcycles count"
    drill_fields: [activity_month, count_off_cycles]
  }

  measure: avg_payslips_per_prm {
    type: average
    sql: ${count_payslips_per_prm} ;;
    value_format: "0.00"
    description: "The average of monthly payslips per prm"
    drill_fields: [activity_month, count_payslips_per_prm]
  }

#}

}

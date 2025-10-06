view: rpt_country_manager_benefits_report_thanksben_allianz {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_accounting.rpt_country_manager_benefits_report_thanksben_allianz
   -- if prod -- analytics.rpt_accounting.rpt_country_manager_benefits_report_thanksben_allianz
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:05/07/25;;
## Updated date:05/07/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    group_label: " IDs"
    sql: ${TABLE}.unique_key ;;
    description: "Unique identifier for each contract and month combination"
  }

  dimension: contract_oid {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.contract_oid ;;
    description: "Public contract identification"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "Entity country code, alpha-2 format"
  }

  dimension: client_selected_plan_name {
    type: string
    sql: ${TABLE}.client_selected_plan_name ;;
    description: "Client selected plan name"
  }

  dimension: benefits_status {
    type: string
    sql: ${TABLE}.benefits_status ;;
    description: "Enrollment status of the benefit during the relevant period"
  }

  dimension: exchange_rate {
    type: number
    value_format_name: decimal_4
    sql: ${TABLE}.exchange_rate ;;
    description: "Conversion rate between the transaction and base currencies"
  }

  dimension: g2n_net_addition {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.g2n_net_addition ;;
    description: "Net addition reported in the gross to net payroll report"
  }

  dimension: g2n_healthcare_benefit {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.g2n_healthcare_benefit ;;
    description: "Healthcare benefit in kind reported in the gross to net payroll report"
  }

  dimension: g2n {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.g2n ;;
    description: "Sum of net addition and healthcare benefit in kind for the contract and month"
  }

  dimension: invoice_health_allowance_plan_cost {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.invoice_health_allowance_plan_cost ;;
    description: "Invoiced cost for the health allowance plan, adjusted to 95% of the original total"
  }

  dimension: eor_legal_name {
    type: string
    sql: ${TABLE}.eor_legal_name ;;
    description: "EOR legal name"
  }

  dimension_group: ref_ {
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
    sql: ${TABLE}.month ;;
    description: "Month of the payroll work cycle or invoice, used for aggregation"
  }

  dimension_group: benefits_start {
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
    sql: ${TABLE}.benefits_start_at ;;
    description: "End date of the enrolled benefit"
  }

  dimension_group: benefits_end {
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
    sql: ${TABLE}.benefits_end_at ;;
    description: "Start date of the enrolled benefit"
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
    description: "payroll cycle start date"
  }

  dimension_group: effective {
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
    sql: ${TABLE}.effective_date ;;
    description: "Date on which the currency rate becomes effective"
  }

  dimension: client_selected_plan_name_array {
    type: string
    sql: ${TABLE}.client_selected_plan_name_array ;;
    description: "Array of distinct plan names selected by the client across records"
  }

#}

}

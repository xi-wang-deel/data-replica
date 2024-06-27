access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}

view: gross_to_net_payroll_report_items {
  label: "Gross to Net Report Items"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.gross_to_net_payroll_report_items
    -- if prod -- analytics.dbt_payroll.gross_to_net_payroll_report_items
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 20-dec-2023;;
## Updated date: 20-dec-2023;;
## Description: 'Looker view with detailed information per contract ID for each Gross to Net report';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      g2n_report_id,
      contract_oid
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: g2n_report_item_id {
    type: string
    group_label: "ID"
    sql: ${TABLE}.g2n_report_item_id ;;
    description: "Unique key for each row"
  }

  dimension: g2n_report_id {
    type: string
    group_label: "ID"
    sql: ${TABLE}.g2n_report_id ;;
    description: "G2N report identification"
  }

  dimension: contract_id {
    type: string
    group_label: "ID"
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID"
  }

  dimension: contract_oid {
    type: string
    group_label: "ID"
    sql: ${TABLE}.contract_oid ;;
    description: "Contract ID"
  }

  dimension: base_salary {
    type: string
    group_label: "G2N item information"
    sql: ${TABLE}.base_salary ;;
    description: ""
  }

  dimension: net_salary {
    type: string
    group_label: "G2N item information"
    sql: ${TABLE}.net_salary ;;
    description: ""
  }

  dimension: employee_name {
    required_access_grants: [can_access_pii_data]
    type: string
    group_label: "G2N item information"
    sql: ${TABLE}.employee_name ;;
    description: ""
  }

  dimension: employer_contribution {
    type: string
    group_label: "G2N item information"
    sql: ${TABLE}.employer_contribution ;;
    description: ""
  }

  dimension: employer_cost {
    type: string
    group_label: "G2N item information"
    sql: ${TABLE}.employer_total_liabilities ;;
    description: ""
  }

  dimension: gross_pay {
    type: string
    group_label: "G2N item information"
    sql: ${TABLE}.gross_pay ;;
    description: ""
  }

  dimension: net_pay {
    type: string
    group_label: "G2N item information"
    sql: ${TABLE}.net_pay ;;
    description: ""
  }

  dimension: paid_through_deel {
    type: string
    group_label: "G2N item information"
    sql: ${TABLE}.paid_through_deel ;;
    description: ""
  }

  dimension: not_paid_through_deel {
    type: string
    group_label: "G2N item information"
    sql: ${TABLE}.not_paid_through_deel ;;
    description: ""
  }

  dimension: total_severance_pay {
    type: string
    group_label: "G2N item information"
    sql: ${TABLE}.total_severance_pay ;;
    description: ""
  }

  dimension: eor_ops_current_paycycle_base_salary {
    type: string
    group_label: "G2N item information"
    sql: ${TABLE}.eor_ops_current_pay_cycle_base_salary ;;
    description: ""
  }

  dimension: eor_ops_severance_payout {
    type: string
    group_label: "G2N item information"
    sql: ${TABLE}.eor_ops_severance_payout ;;
    description: ""
  }

  dimension: eor_ops_net_salary {
    type: string
    group_label: "G2N item information"
    sql: ${TABLE}.eor_ops_net_salary ;;
    description: ""
  }

  dimension: eor_ops_vacation_accrual_payout {
    type: string
    group_label: "G2N item information"
    sql: ${TABLE}.eor_ops_vacation_accrual_payout ;;
    description: ""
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
    sql: ${TABLE}.created_at ;;
    description: "G2N report item creation date"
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
    sql: ${TABLE}.updated_at ;;
    description: "G2N report item update date"
  }

#}

##################
#----MEASURES----#
##################

#{


  measure: count {
    hidden: no
    type: count
    label: "Count G2N Item"
    description: "Count of item per G2N report"
    drill_fields: [detail*]
  }

#}

}

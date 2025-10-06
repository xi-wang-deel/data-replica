view: contract_deposits {
  sql_table_name:
   -- if dev -- dev_analytics.finance.contract_deposits
   -- if prod -- analytics.finance.contract_deposits
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:10/08/24;;
## Updated date:10/08/24;;
## Description:'A list of all deposits and refunds, for EOR, GP and SHIELD at the contract granularity';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: contract_id {
    type: string
    primary_key: yes
    group_label: " IDs"
    sql: ${TABLE}.contract_id ;;
    description: "Numerical contract D from Deel platform"
  }

  dimension: contract_oid {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform."
  }

  dimension: organization_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.organization_id ;;
    description: "organization id"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "this will be helpful for downstream models - set to GP for all EOR related deposits and refunds"
  }

  dimension: refund_amount_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.refund_amount_usd ;;
    description: "aggregated refund amount in USD for contract"
  }

  dimension: refund_for_contract_termination_amount_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.refund_for_contract_termination_amount_usd ;;
    description: "final refund based on termination / end of contract"
  }

  dimension: refund_before_contract_termination_amount_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.refund_before_contract_termination_amount_usd ;;
    description: "aggregated refund amount in USD before end of contract"
  }

  dimension: deposit_standard_accrual_amount_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.deposit_standard_accrual_amount_usd ;;
    description: "aggregated standard accrual deposit amount in USD"
  }

  dimension: deposit_refund_repayment_amount_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.deposit_refund_repayment_amount_usd ;;
    description: "aggregated refund returned amount in USD"
  }

  dimension: deposit_standard_amount_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.deposit_standard_amount_usd ;;
    description: "aggregated standard deposit amount in USD"
  }

  dimension: deposit_amount_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.deposit_amount_usd ;;
    description: "aggregated deposit amount in USD for contract deposit position"
  }

  dimension: net_amount_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.net_amount_usd ;;
    description: "aggregated deposit and refund amount in USD for contract net position"
  }

  dimension_group: first_deposit_date {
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
    sql: ${TABLE}.first_deposit_date ;;
    description: "date of first deposit made by client"
  }

  dimension_group: last_deposit_date {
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
    sql: ${TABLE}.last_deposit_date ;;
    description: "date of last deposit made by client"
  }

  dimension_group: first_refund_date {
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
    sql: ${TABLE}.first_refund_date ;;
    description: "date of first refund made to client"
  }

  dimension_group: last_refund_date {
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
    sql: ${TABLE}.last_refund_date ;;
    description: "date of last refund made to client"
  }

  dimension: refund_for_contract_termination_from_date {
    type: date
    sql: ${TABLE}.refund_for_contract_termination_from_date ;;
    description: "Date after which deposit's refunds from contract end are expected."
  }

#}

}

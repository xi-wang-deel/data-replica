view: contract_movements_monthly {
  sql_table_name:
    -- if dev -- dev_analytics.contracts.contract_movements_monthly
    -- if prod -- analytics.contracts.contract_movements_monthly
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:01/22/24;;
## Updated date:01/22/24;;
## Description:'This table shows the daily movements between contract types and the effect on revenue.';;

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

  dimension: unique_key {
    group_label: "Origin contract"
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique id"
  }

  dimension_group: activation {
    group_label: "Contract movement metrics"
    type: time
    timeframes: [
      raw,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."ACTIVATION_MONTH" AS TIMESTAMP_NTZ) ;;
    description: "Activation month of the contract (next contract) that the previous contract has been converted into."
  }

  dimension_group: deactivation {
    group_label: "Contract movement metrics"
    type: time
    timeframes: [
      raw,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."DEACTIVATED_AT" AS TIMESTAMP_NTZ) ;;
    description: "Deactivation month of the contract that was converted to a different contract type."
  }

  dimension: organization_id {
    type: number
    group_label: "Organization"
    sql: ${TABLE}.organization_id ;;
    description: "Related id to organization table"
  }

  dimension: active_contract_count {
    type: number
    group_label: "Organization"
    sql: ${TABLE}.active_contract_count ;;
    description: "Total number of active contracts"
  }

  dimension: contract_type_main {
    type: string
    group_label: "Origin contract"
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
    1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
    2. EOR
    3. GP
    4. HRIS
    5. PEO"
  }

  dimension: contract_type_group {
    type: string
    group_label: "Origin contract"
    sql: ${TABLE}.contract_type_group ;;
    description: "Shows the type of contract. There are 3 main contract types deel has;
    1. IC
    a. Pay as you go: pay_as_you_go_time_based, payg_tasks
    b. Fixed-term contract: ongoing_time_based
    c. Milestone: payg_milestones
    2. EOR: eor
    3. Direct Employee
    a. GP: global_payroll
    b. HRIS: hris_direct_employee
    4. PEO: peo"
  }

  dimension: is_created_through_contract_transition_flow {
    type: yesno
    group_label: "Contract movement metrics"
    sql: ${TABLE}.is_created_through_contract_transition_flow ;;
    description: "Shows true if the given contract was initiated using the contract transition feature."
  }

  dimension: is_initiating_contract_of_transition_flow {
    type: yesno
    group_label: "Contract movement metrics"
    sql: ${TABLE}.is_initiating_contract_of_transition_flow ;;
    description: "Shows true if the given contract was the old contract initiating a transition to a different contract type using the contract transition feature."
  }

  dimension: avg_active_duration {
    type: number
    group_label: "Origin contract"
    sql: ${TABLE}.avg_active_duration ;;
    description: "Avg days that the origin contract stayed activated"
  }

  dimension: avg_days_to_reactivate {
    type: number
    group_label: "Contract movement metrics"
    sql: ${TABLE}.avg_days_to_reactivate ;;
    description: "Avg days to reactivate between the previous and next contracts"
  }

  dimension: num_converted_contracts_to_ic {
    type: number
    group_label: "Contract movement metrics"
    sql: ${TABLE}.num_converted_contracts_to_ic ;;
    description: "Number of contracts that is converted to ic contract."
  }

  dimension: num_converted_contracts_to_shield {
    type: number
    group_label: "Contract movement metrics"
    sql: ${TABLE}.num_converted_contracts_to_shield ;;
    description: "Number of contracts that is converted to shield contract."
  }

  dimension: num_converted_contracts_to_eor {
    type: number
    group_label: "Contract movement metrics"
    sql: ${TABLE}.num_converted_contracts_to_eor ;;
    description: "Number of contracts that is converted to eor contract."
  }

  dimension: num_converted_contracts_to_gp {
    type: number
    group_label: "Contract movement metrics"
    sql: ${TABLE}.num_converted_contracts_to_gp ;;
    description: "Number of contracts that is converted to gp contract."
  }

  dimension: num_converted_contracts_to_hris {
    type: number
    group_label: "Contract movement metrics"
    sql: ${TABLE}.num_converted_contracts_to_hris ;;
    description: "Number of contracts that is converted to hris contract."
  }

  dimension: num_converted_contracts_to_peo {
    type: number
    group_label: "Contract movement metrics"
    sql: ${TABLE}.num_converted_contracts_to_peo ;;
    description: "Number of contracts that is converted to peo contract."
  }

  dimension: avg_monthly_revenue_change_usd {
    type: number
    group_label: "Contract movement metrics"
    sql: ${TABLE}.avg_monthly_revenue_change_usd ;;
    description: "Avg difference between the avg monthly revenue of the previous and the next contracts."
  }

  dimension: revenue_change_usd {
    type: number
    group_label: "Contract movement metrics"
    sql: ${TABLE}.total_revenue_change_usd ;;
    description: "Difference between the total revenue generated by the previous and the next contracts."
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

#}

}

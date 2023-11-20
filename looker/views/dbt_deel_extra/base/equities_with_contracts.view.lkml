view: equities_with_contracts {
  sql_table_name: dbt_deel_extra.equities_with_contracts ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:11/17/23;;
## Updated date:11/17/23;;
## Description:'View for tracking equity metrics in contract granularity';;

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

  dimension: equity_id {
    type: number
    group_label: "Equity"
    sql: ${TABLE}.equity_id ;;
    description: "Equity id"
  }

  dimension: hris_profile_id {
    type: number
    group_label: "Equity"
    sql: ${TABLE}.hris_profile_id ;;
    description: "Reference to the Hris Profile entity"
  }

  dimension: organization_id {
    type: number
    group_label: "Equity"
    sql: ${TABLE}.organization_id ;;
    description: "Reference to the Organization entity"
  }

  dimension: contract_id {
    type: number
    group_label: "Contract details"
    sql: ${TABLE}.contract_id ;;
    description: "Numerical contract D from Deel platform"
  }

  dimension: contract_oid {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform."
  }

  dimension: contract_type_group {
    type: string
    group_label: "Contract details"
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

  dimension: contract_type_main {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
    1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
    2. EOR
    3. GP
    4. HRIS
    5. PEO"
  }

  dimension: is_contract_active {
    type: yesno
    group_label: "Contract details"
    sql: ${TABLE}.is_contract_active ;;
    description: "Boolean showing whether the contract is currently active or not"
  }

  dimension: is_shielded {
    type: yesno
    group_label: "Contract details"
    sql: ${TABLE}.is_shielded ;;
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

#}

}

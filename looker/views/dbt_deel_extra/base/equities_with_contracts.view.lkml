view: equities_with_contracts {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_extra.equities_with_contracts
    -- if prod -- analytics.dbt_deel_extra.equities_with_contracts
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:11/17/23;;
## Updated date:04/03/24;;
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

  dimension: client_profile_id {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.client_profile_id ;;
    description: "Profile id of the users that are of type = 'client'"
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


  dimension: status {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.status ;;
    description: "Current contract status. One of the following values:

| status                            | definition                                       |
|-----------------------------------|--------------------------------------------------|
| new                               |                                                  |
| under_review                      |                                                  |
| waiting_for_employee_contract     |                                                  |
| waiting_for_client_sign           |                                                  |
| waiting_for_contractor_sign       |                                                  |
| waiting_for_eor_sign              |                                                  |
| waiting_for_employee_sign         |                                                  |
| processing_payment                |                                                  |
| awaiting_deposit_paymen           |                                                  |
| in_progress                       |                                                  |
| rejected                          |                                                  |
| waiting_for_client_payment        |                                                  |
| user_cancelled                    |                                                  |
| cancelled                         |                                                  |
| completed                         |                                                  |
"
  }

  dimension: eor_employment_country {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.eor_employment_country ;;
    description: "Country of employment"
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
    description: "Boolean showing whether this is a shielded ic contract"
  }

  dimension: effective_date {
    type: date
    group_label: "Contract details"
    sql: ${TABLE}.effective_date ;;
    description: "Date when contract becomes effective (start date)"
  }

  dimension_group: ic_contractor_invited_at {
    group_label: "Contract details"
    sql: ${TABLE}.ic_contractor_invited_at ;;
    description: "Timestamp of the last invitation sent by the creator of the contract (client) to the other signing party (contractor)"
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
  }

  dimension_group: ic_client_invited_at {
    group_label: "Contract details"
    sql: ${TABLE}.ic_client_invited_at ;;
    description: "Timestamp of the last invitation sent by the creator of the contract (contractor) to the other signing party (client)"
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
  }

  dimension_group: activated_at {
    group_label: "Contract details"
    sql: ${TABLE}.activated_at ;;
    description: "Timestamp where the contract becomes active (activation logic is different for each contract type)"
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
  }

  dimension_group: deactivated_at {
    group_label: "Contract details"
    sql: ${TABLE}.deactivated_at ;;
    description: "Timestamp where the contract becomes deactive (deactivation logic is different for each contract type)"
    type: time
    timeframes: [time, date, week, month, year, raw]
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

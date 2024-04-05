view: dim_payroll_employments {
  label: "dim_payroll_employments"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.dim_payroll_employments
    -- if prod -- analytics.dbt_payroll.dim_payroll_employments
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:02/01/2024;;
## Updated date:02/01/24;;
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

  dimension: employment_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.employment_id ;;
    description: "Primary key"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Oid of the contract/employee"
  }

  dimension: payroll_legal_entity_id {
    type: string
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Legal entity id"
  }

  dimension: gp_contract_id {
    type: number
    sql: ${TABLE}.gp_contract_id ;;
    description: "External ID of employment contract, in case employment refers to GP employee"
  }

  dimension: client_team_id {
    type: number
    sql: ${TABLE}.client_team_id ;;
    description: ""
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID of the client"
  }

  dimension: contract_status {
    type: string
    sql: ${TABLE}.contract_status ;;
    description: "Original status in the global_payroll contract"
  }

  dimension: is_active_now {
    type: yesno
    sql: ${TABLE}.is_active_now ;;
    description: "Boolean showing whether the contract is currently active or not"
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Type of the contract, e.g, eor, global_payroll."
  }

  dimension: eor_pay_day {
    type: number
    sql: ${TABLE}.eor_pay_day ;;
    description: "Pay date of the EOR"
  }

  dimension: is_payroll_entity_setting_active {
    type: yesno
    sql: ${TABLE}.is_payroll_entity_setting_active ;;
    description: "Boolean flag from payroll settings to identify if payroll entity is active"
  }

  dimension: is_migrated_from_previous_payroll_provider {
    type: yesno
    sql: ${TABLE}.is_migrated_from_previous_payroll_provider ;;
    description: "Boolean flag  to identify if payroll entity was migrated from a previous payroll provider"
  }

  dimension: is_registered_by_icp {
    type: yesno
    sql: ${TABLE}.is_registered_by_icp ;;
    description: "Boolean flag to identify if employee is registered n ICP system"
  }

  dimension: is_onboarding_integrated_api {
    type: yesno
    sql: ${TABLE}.is_onboarding_integrated_api ;;
    description: "Boolean flag to identify if the onboarding integration between ICP system and payroll system was done by API/bot"
  }

  dimension: eor_expected_pay_date {
    type: date
    sql: ${TABLE}.eor_expected_pay_date ;;
    description: "Expected pay date for eor entity. We take the min() end date from raw here in case there are multiple records"
  }

  dimension_group: last_payment {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_payment_at ;;
    description: "Last payment date for the contract          "
  }

  dimension: starter_cycle_start_date {
    type: date
    sql: ${TABLE}.starter_cycle_start_date ;;
    description: "Start date of employee's payroll cycle with starter label"
  }

  dimension: leaver_cycle_start_date {
    type: date
    sql: ${TABLE}.leaver_cycle_start_date ;;
    description: "Start date of employee's first payroll cycle with leaver label"
  }

  dimension: first_cycle_start_date {
    type: date
    sql: ${TABLE}.first_cycle_start_date ;;
    description: "Start date of the employee's first payroll cycle"
  }

  dimension: last_cycle_start_date {
    type: date
    sql: ${TABLE}.last_cycle_start_date ;;
    description: "Start date of the employee's last payroll cycle"
  }

  dimension: registered_by_icp_date {
    type: date
    sql: ${TABLE}.registered_by_icp_date ;;
    description: "Date of employee's registered in the ICP system. It can be used as a employee`s onboarding date    "
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_employees {
    hidden: no
    type: count
    drill_fields: [detail*]
    description: "count of employees"
  }

#}

}

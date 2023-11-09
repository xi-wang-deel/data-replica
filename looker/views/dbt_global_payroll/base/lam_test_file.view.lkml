view: lam_test_file {
  label: "test file"
  sql_table_name: dbt_payroll.lam_test_file ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:11/09/23;;
## Updated date:11/09/23;;
## Description:Lam test file please ignore;;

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

  dimension: payroll_legal_entity_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: ""
  }

  dimension: icp_id {
    type: number
    sql: ${TABLE}.icp_id ;;
    description: ""
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: ""
  }

  dimension: cycle_type {
    type: string
    sql: ${TABLE}.cycle_type ;;
    description: ""
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: ""
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: ""
  }

  dimension: payment_method {
    type: string
    sql: ${TABLE}.payment_method ;;
    description: ""
  }

  dimension: is_payroll_entity_setting_active {
    type: yesno
    sql: ${TABLE}.is_payroll_entity_setting_active ;;
    description: ""
  }

  dimension: has_embedded_payroll_enabled {
    type: yesno
    sql: ${TABLE}.has_embedded_payroll_enabled ;;
    description: ""
  }

  dimension: is_soft_gp_enabled {
    type: yesno
    sql: ${TABLE}.is_soft_gp_enabled ;;
    description: ""
  }

  dimension: was_onboarded_with_existing_payroll_provider {
    type: yesno
    sql: ${TABLE}.was_onboarded_with_existing_payroll_provider ;;
    description: ""
  }

  dimension: has_allowed_gp_employee_app_access {
    type: yesno
    sql: ${TABLE}.has_allowed_gp_employee_app_access ;;
    description: ""
  }

  dimension: is_payroll_entity_active {
    type: yesno
    sql: ${TABLE}.is_payroll_entity_active ;;
    description: ""
  }

  dimension: has_active_payroll_events {
    type: yesno
    sql: ${TABLE}.has_active_payroll_events ;;
    description: ""
  }

  dimension: is_deactivated_entity {
    type: yesno
    sql: ${TABLE}.is_deactivated_entity ;;
    description: ""
  }

  dimension: is_first_onboarded_entity {
    type: yesno
    sql: ${TABLE}.is_first_onboarded_entity ;;
    description: ""
  }

  dimension: open_payroll_events {
    type: number
    sql: ${TABLE}.open_payroll_events ;;
    description: ""
  }

  dimension: switched_to_deel_payment_at {
    type: date
    sql: ${TABLE}.switched_to_deel_payment_at ;;
    description: ""
  }

  dimension_group: gp_enabled_at {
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
    sql: ${TABLE}.gp_enabled_at ;;
    description: ""
  }

  dimension: first_payroll_cycle_generated_at {
    type: date
    sql: ${TABLE}.first_payroll_cycle_generated_at ;;
    description: ""
  }

  dimension: time_to_onboard_entity_hours_raw {
    type: number
    sql: ${TABLE}.time_to_onboard_entity_hours_raw ;;
    description: ""
  }

  dimension: time_to_onboard_entity_days {
    type: number
    sql: ${TABLE}.time_to_onboard_entity_days ;;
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
    description: ""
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
    description: ""
  }

  dimension_group: deactivated_at {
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
    sql: ${TABLE}.deactivated_at ;;
    description: ""
  }

  dimension: is_p90 {
    type: yesno
    sql: ${TABLE}.is_p90 ;;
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

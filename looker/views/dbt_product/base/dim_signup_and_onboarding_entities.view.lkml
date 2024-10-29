view: dim_signup_and_onboarding_entities {
  sql_table_name:
   -- if dev -- dev_analytics.onboarding.dim_signup_and_onboarding_entities
   -- if prod -- analytics.onboarding.dim_signup_and_onboarding_entities
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:06/25/24;;
## Updated date:06/25/24;;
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

  dimension: entity_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.legal_entity_id ;;
    description: "Entity id"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Unique key"
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "what type of profile is the granularity of the row"
  }

  dimension: checklist_type {
    type: string
    sql: ${TABLE}.checklist_type ;;
    description: "Type of the checklist associated with the onboarding step"
  }

  dimension_group: entity_created_at {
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
    sql: ${TABLE}.entity_created_at ;;
    description: "Timestamp of when the entity was created"
  }

  dimension_group: organization_created_at {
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
    sql: ${TABLE}.organization_created_at ;;
    description: "Timestamp of when the organization was created"
  }

  dimension: is_global_payroll_onboarding_completed {
    type: yesno
    sql: ${TABLE}.is_global_payroll_onboarding_completed ;;
    description: "Indicates if the whole global payroll onboarding process was completed"
  }

  dimension_group: global_payroll_onboarding_completed_at {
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
    sql: ${TABLE}.global_payroll_completed_at ;;
    description: "timestamp for the entity completing all steps of the onboarding process"
  }

  dimension_group: global_payroll_onboarding_started_at {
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
    sql: ${TABLE}.earliest_global_payroll_step_completed_at ;;
    description: "timestamp for the enitity completing the first step of the process"
  }

  dimension_group: activate_global_payroll_step_at {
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
    sql: ${TABLE}.activate_global_payroll_step_at ;;
    description: "Step completed at"
  }

  dimension_group: add_your_people_step_at {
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
    sql: ${TABLE}.add_your_people_step_at ;;
    description: "Step completed at"
  }

  dimension_group: first_payroll_cycle_step_at {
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
    sql: ${TABLE}.first_payroll_cycle_step_at ;;
    description: "Step completed at"
  }

  dimension_group: pay_deposit_step_at {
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
    sql: ${TABLE}.pay_deposit_step_at ;;
    description: "Step completed at"
  }

  dimension_group: upload_registration_documents_step_at {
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
    sql: ${TABLE}.upload_registration_documents_step_at ;;
    description: "Step completed at"
  }

  dimension_group: parallel_run_step_at {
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
    sql: ${TABLE}.parallel_run_step_at ;;
    description: "Step completed at"
  }

  dimension: is_activate_global_payroll_step_completed {
    type: yesno
    sql: ${TABLE}.is_activate_global_payroll_step_completed ;;
    description: "Indicates if activate payroll step was completed"
  }

  dimension: is_add_your_people_step_completed {
    type: yesno
    sql: ${TABLE}.is_add_your_people_step_completed ;;
    description: "Indicates if add your people step was completed"
  }

  dimension: is_first_payroll_cycle_step_completed {
    type: yesno
    sql: ${TABLE}.is_first_payroll_cycle_step_completed ;;
    description: "Indicates if first payroll cycle step was completed"
  }

  dimension: is_pay_deposit_step_completed {
    type: yesno
    sql: ${TABLE}.is_pay_deposit_step_completed ;;
    description: "Indicates if pay deposit step was completed"
  }

  dimension: is_upload_registration_documents_step_completed {
    type: yesno
    sql: ${TABLE}.is_upload_registration_documents_step_completed ;;
    description: "Indicates if upload registration documents step was completed"
  }

  dimension: is_parallel_run_step_completed {
    type: yesno
    sql: ${TABLE}.is_parallel_run_step_completed ;;
    description: "Indicates if parallel run step was completed"
  }

  dimension: is_new_gp_onboarding {
    type: yesno
    sql: ${TABLE}.is_new_gp_onboarding ;;
    description: "Boolean for user going through GP activation using the new framework"
  }

  dimension: is_activate_global_payroll_step_visible {
    type: yesno
    sql: ${TABLE}.is_activate_global_payroll_step_visible ;;
    description: "Indicates if activate payroll step is visible"
  }

  dimension: is_add_your_people_step_visible {
    type: yesno
    sql: ${TABLE}.is_add_your_people_step_visible ;;
    description: "Indicates if add your people step is visible"
  }

  dimension: is_first_payroll_cycle_step_visible {
    type: yesno
    sql: ${TABLE}.is_first_payroll_cycle_step_visible ;;
    description: "Indicates if first payroll cycle step is visible"
  }

  dimension: is_pay_deposit_step_visible {
    type: yesno
    sql: ${TABLE}.is_pay_deposit_step_visible ;;
    description: "Indicates if pay deposit step is visible"
  }

  dimension: is_upload_registration_documents_step_visible {
    type: yesno
    sql: ${TABLE}.is_upload_registration_documents_step_visible ;;
    description: "Indicates if upload registration documents step is visible"
  }

  dimension: is_parallel_run_step_visible {
    type: yesno
    sql: ${TABLE}.is_parallel_run_step_visible ;;
    description: "Indicates if parallel run step is visible"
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

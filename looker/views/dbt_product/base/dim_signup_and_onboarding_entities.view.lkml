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
## Created date:01/13/25;;
## Updated date:01/13/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: entity_id {
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    primary_key: yes
    description: "Entity id"
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "What type of profile is the granularity of the row"
  }

  dimension_group: legal_entity_created_at {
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
    sql: ${TABLE}.legal_entity_created_at ;;
    description: ""
  }

  dimension_group: product_payroll_activation_completed_at {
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
    sql: ${TABLE}.product_payroll_activation_completed_at ;;
    description: ""
  }

  dimension_group: step_gp_add_people_title_step_at {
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
    sql: ${TABLE}.step_gp_add_people_title_step_at ;;
    description: ""
  }

  dimension_group: earliest_product_global_payroll_step_completed_at {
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
    sql: ${TABLE}.earliest_product_global_payroll_step_completed_at ;;
    description: ""
  }

  dimension_group: step_gp_first_payroll_cycle_title_step_at {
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
    sql: ${TABLE}.step_gp_first_payroll_cycle_title_step_at ;;
    description: ""
  }

  dimension_group: product_global_payroll_completed_at {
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
    sql: ${TABLE}.product_global_payroll_completed_at ;;
    description: ""
  }

  dimension_group: step_gp_parallel_run_title_step_at {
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
    sql: ${TABLE}.step_gp_parallel_run_title_step_at ;;
    description: ""
  }

  dimension_group: step_gp_pay_deposit_title_step_at {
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
    sql: ${TABLE}.step_gp_pay_deposit_title_step_at ;;
    description: ""
  }

  dimension_group: step_peo_upload_documents_title_step_at {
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
    sql: ${TABLE}.step_peo_upload_documents_title_step_at ;;
    description: ""
  }

  dimension_group: step_gp_upload_documents_title_step_at {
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
    sql: ${TABLE}.step_gp_upload_documents_title_step_at ;;
    description: "Datetime when the uploading of the onboarding documents has been finalized"
  }

  dimension: is_new_gp_onboarding {
    type: yesno
    sql: ${TABLE}.is_new_gp_onboarding ;;
    description: "Is the gp product onboarded using the new client onboarding framework"
  }

  dimension: is_product_payroll_activation_completed {
    type: yesno
    sql: ${TABLE}.is_product_payroll_activation_completed ;;
    description: ""
  }

  dimension: is_step_gp_add_people_title_step_completed {
    type: yesno
    sql: ${TABLE}.is_step_gp_add_people_title_step_completed ;;
    description: ""
  }

  dimension: is_step_gp_first_payroll_cycle_title_step_completed {
    type: yesno
    sql: ${TABLE}.is_step_gp_first_payroll_cycle_title_step_completed ;;
    description: ""
  }

  dimension: is_product_global_payroll_completed {
    type: yesno
    sql: ${TABLE}.is_product_global_payroll_completed ;;
    description: ""
  }

  dimension: is_step_gp_parallel_run_title_step_completed {
    type: yesno
    sql: ${TABLE}.is_step_gp_parallel_run_title_step_completed ;;
    description: ""
  }

  dimension: is_step_gp_pay_deposit_title_step_completed {
    type: yesno
    sql: ${TABLE}.is_step_gp_pay_deposit_title_step_completed ;;
    description: ""
  }

  dimension: is_step_peo_upload_documents_title_step_completed {
    type: yesno
    sql: ${TABLE}.is_step_peo_upload_documents_title_step_completed ;;
    description: ""
  }

  dimension: is_step_gp_upload_documents_title_step_completed {
    type: yesno
    sql: ${TABLE}.is_step_gp_upload_documents_title_step_completed ;;
    description: "Boolean flag is the uploading of the onboarding documents has been finalized"
  }

  dimension: is_step_activate_payroll_title_step_visible {
    type: yesno
    sql: ${TABLE}.is_step_activate_payroll_title_step_visible ;;
    description: ""
  }

  dimension: is_step_gp_add_people_title_step_visible {
    type: yesno
    sql: ${TABLE}.is_step_gp_add_people_title_step_visible ;;
    description: ""
  }

  dimension: is_step_gp_first_payroll_cycle_title_step_visible {
    type: yesno
    sql: ${TABLE}.is_step_gp_first_payroll_cycle_title_step_visible ;;
    description: ""
  }

  dimension: is_step_gp_parallel_run_title_step_visible {
    type: yesno
    sql: ${TABLE}.is_step_gp_parallel_run_title_step_visible ;;
    description: ""
  }

  dimension: is_step_gp_pay_deposit_title_step_visible {
    type: yesno
    sql: ${TABLE}.is_step_gp_pay_deposit_title_step_visible ;;
    description: ""
  }

  dimension: is_step_gp_upload_documents_title_step_visible {
    type: yesno
    sql: ${TABLE}.is_step_gp_upload_documents_title_step_visible ;;
    description: ""
  }

  dimension: minutes_in_global_payroll {
    type: number
    sql: ${TABLE}.minutes_in_global_payroll ;;
    description: ""
  }

#}

}

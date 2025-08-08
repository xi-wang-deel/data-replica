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
## Created date:01/16/25;;
## Updated date:01/16/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: legal_entity_id {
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

  dimension_group: global_payroll_completed_at {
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
    group_label: "GP Onboarding"
    description: ""
  }

  dimension_group: peo_first_enabled_at {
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
    sql: ${TABLE}.peo_first_enabled_at ;;
    group_label: "PEO Onboarding"
    description: "Date the organization activated PEO for the first time"
  }

  dimension_group: payroll_activation_completed_at {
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
    sql: ${TABLE}.payroll_activation_completed_at ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension_group: peo_post_activation_completed_at {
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
    sql: ${TABLE}.peo_post_activation_completed_at ;;
    group_label: "PEO Onboarding"
    description: ""
  }

  dimension: is_global_payroll_completed {
    type: yesno
    sql: ${TABLE}.is_global_payroll_completed ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension: is_payroll_activation_completed {
    type: yesno
    sql: ${TABLE}.is_payroll_activation_completed ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension: is_peo_post_activation_completed {
    type: yesno
    sql: ${TABLE}.is_peo_post_activation_completed ;;
    group_label: "PEO Onboarding"
    description: ""
  }

  dimension_group: gp_activate_gp_step_at {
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
    sql: ${TABLE}.gp_activate_gp_step_at ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension_group: activate_payroll_step_at {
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
    sql: ${TABLE}.activate_payroll_step_at ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension_group: gp_add_people_step_at {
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
    sql: ${TABLE}.gp_add_people_step_at ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension_group: gp_upload_documents_step_at {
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
    sql: ${TABLE}.gp_upload_documents_step_at ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension_group: gp_first_payroll_cycle_step_at {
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
    sql: ${TABLE}.gp_first_payroll_cycle_step_at ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension_group: gp_pay_deposit_step_at {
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
    sql: ${TABLE}.gp_pay_deposit_step_at ;;
    group_label: "GP Onboarding"
  }

  dimension: is_new_gp_onboarding {
    type: yesno
    sql: ${TABLE}.is_new_gp_onboarding ;;
    group_label: "GP Onboarding"
    description: "Is the gp product onboarded using the new client onboarding framework"
  }

  dimension: is_product_payroll_activation_completed {
    type: yesno
    sql: ${TABLE}.is_product_payroll_activation_completed ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension_group: gp_parallel_run_step_at {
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
    sql: ${TABLE}.gp_parallel_run_step_at ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension_group: peo_add_people_step_at {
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
    sql: ${TABLE}.peo_add_people_step_at ;;
    group_label: "PEO Onboarding"
    description: ""
  }

  dimension_group: peo_upload_documents_step_at {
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
    sql: ${TABLE}.peo_upload_documents_step_at ;;
    group_label: "PEO Onboarding"
    description: ""
  }

  dimension_group: peo_enroll_in_benefits_step_at {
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
    sql: ${TABLE}.peo_enroll_in_benefits_step_at ;;
    group_label: "PEO Onboarding"
    description: ""
  }

  dimension: is_gp_activate_gp_step_completed {
    type: yesno
    sql: ${TABLE}.is_gp_activate_gp_step_completed ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension: is_activate_payroll_step_completed {
    type: yesno
    sql: ${TABLE}.is_activate_payroll_step_completed ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension: is_gp_add_people_step_completed {
    type: yesno
    sql: ${TABLE}.is_gp_add_people_step_completed ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension: is_gp_upload_documents_step_completed {
    type: yesno
    sql: ${TABLE}.is_gp_upload_documents_step_completed ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension: is_gp_first_payroll_cycle_step_completed {
    type: yesno
    sql: ${TABLE}.is_gp_first_payroll_cycle_step_completed ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension: is_gp_pay_deposit_step_completed {
    type: yesno
    sql: ${TABLE}.is_gp_pay_deposit_step_completed ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension: is_gp_parallel_run_step_completed {
    type: yesno
    sql: ${TABLE}.is_gp_parallel_run_step_completed ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension: is_peo_add_people_step_completed {
    type: yesno
    sql: ${TABLE}.is_peo_add_people_step_completed ;;
    group_label: "PEO Onboarding"
    description: ""
  }

  dimension: is_peo_upload_documents_step_completed {
    type: yesno
    sql: ${TABLE}.is_peo_upload_documents_step_completed ;;
    group_label: "PEO Onboarding"
    description: ""
  }

  dimension: is_peo_enroll_in_benefits_step_completed {
    type: yesno
    sql: ${TABLE}.is_peo_enroll_in_benefits_step_completed ;;
    group_label: "PEO Onboarding"
    description: ""
  }

  dimension: minutes_in_global_payroll {
    type: number
    sql: ${TABLE}.minutes_in_global_payroll ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension: minutes_in_payroll_activation {
    type: number
    sql: ${TABLE}.minutes_in_payroll_activation ;;
    group_label: "GP Onboarding"
    description: ""
  }

  dimension: minutes_in_peo_post_activation {
    type: number
    sql: ${TABLE}.minutes_in_peo_post_activation ;;
    group_label: "PEO Onboarding"
    description: ""
  }

#}

}

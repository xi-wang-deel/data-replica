view: dim_gp_pricing {
  label: "dim_gp_pricing"
  sql_table_name:
    -- if dev -- dev_analytics.payroll.dim_gp_pricing
    -- if prod -- analytics.payroll.dim_gp_pricing
    ;;


##################
#---VIEW ADMIN---#
##################

#{

## Owner: Joao Ducatti ;;
## Created date: 30-jan-24;;
## Updated date: 29-Jan-25;;
## Description: 'GP pricing per entity displayed in the admin, except treasury fee added in a separate model';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      legal_entity_id,
      pricing_plan_name,
      currency
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pricing_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.pricing_id ;;
    description: "Pricing Identifier"
  }

  dimension: creator_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.creator_id ;;
    description: "Person who applied the pricing to the organization or team"
  }

  dimension: legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.legal_entity_id ;;
    description: "Entity ID"
  }

  dimension: fee_type {
    type: string
    group_label: "Pricing Information"
    sql: ${TABLE}.fee_type ;;
    description: "Type of the fee, FLAT, PER_CONTRACT, et"
  }

  dimension: type {
    type: string
    group_label: "Pricing Information"
    sql: ${TABLE}.type ;;
    description: "Type of the pricing plan, can be either PRESET or CUSTOM"
  }

  dimension: pricing_plan_name {
    type: string
    group_label: "Pricing Information"
    sql: ${TABLE}.pricing_plan_name ;;
    description: "Name of the pricing plan"
  }

  dimension: breakpoint_sequence {
    type: string
    group_label: "Pricing Information"
    sql: ${TABLE}.breakpoint_sequence ;;
    description: "A incremental number to maintain the order of the breakpoints"
  }

  dimension: lower_bound_contracts_count {
    type: string
    group_label: "Pricing Information"
    sql: ${TABLE}.lower_bound_contracts_count ;;
    description: "Minimum number of contracts to apply the fee, starter fee and leaver fee"
  }

  dimension: upper_bound_contracts_count {
    type: string
    group_label: "Pricing Information"
    sql: ${TABLE}.upper_bound_contracts_count ;;
    description: "Maximum number of contracts to apply the fee, starter fee and leaver fee"
  }

  dimension: currency {
    type: string
    group_label: "Pricing Information"
    sql: ${TABLE}.currency ;;
    description: "Currency of the pricing configuration"
  }

  dimension: minimum_monthly_fee {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.minimum_monthly_fee ;;
    description: "Minimal monthly fee for a global payroll entity"
  }

  dimension: platform_fee_discount {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.platform_fee_discount ;;
    description: "Percentage of discount for entity global payroll fees"
  }

  dimension: funding_fee {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.funding_fee ;;
    description: "Fee for handling entity cycle funding with Deel (percentage)"
  }

  dimension: off_cycle_fee_per_employee {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.off_cycle_fee_per_employee ;;
    description: "Off cycle fee per employee"
  }

  dimension: payroll_connect_fee_per_employee {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.payroll_connect_fee_per_employee ;;
    description: "Fee per employee for payroll connect"
  }

  dimension: eoy_report_fee_per_employee {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.eoy_report_fee_per_employee ;;
    description: "End of the year report fee per employee"
  }

  dimension: setup_entity_fee_flat {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.setup_entity_fee_flat ;;
    description: "Flat fee charged for setting up legal entities"
  }

  dimension: off_cycle_fee_flat {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.off_cycle_fee_flat ;;
    description: "Off cycle fee flat"
  }

  dimension: payroll_connect_fee_min_flat {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.payroll_connect_fee_min_flat ;;
    description: "Minimum total fee for payroll connect"
  }

  dimension: reports_fee_per_hour {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.reports_fee_per_hour ;;
    description: "Reports fee per hour"
  }

  dimension: payroll_connect_setup_entity_fee_flat {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.payroll_connect_setup_entity_fee_flat ;;
    description: "Flat fee for payroll connect"
  }

  dimension: global_rerun_fee_flat {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.global_rerun_fee_flat ;;
    description: "Global rerun fee flat"
  }

  dimension: assistance_creating_branch_fee_per_branch {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.assistance_creating_branch_fee_per_branch ;;
    description: "Assistance creating a branch fee"
  }

  dimension: meal_voucher_fee_per_employee {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.meal_voucher_fee_per_employee ;;
    description: "Meal voucher fee per employee"
  }

  dimension: assistance_legal_control_fee_per_hour {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.assistance_legal_control_fee_per_hour ;;
    description: "assistance legal control fee per hour"
  }

  dimension: assistance_opening_bank_account_fee_per_account {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.assistance_opening_bank_account_fee_per_account ;;
    description: "Assistance opening bank account fee"
  }

  dimension: employee_agreement_fee_per_contract {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.employee_agreement_fee_per_contract ;;
    description: "Employee agreement fee per contract"
  }

  dimension: exceptional_matters_fee_per_hour {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.exceptional_matters_fee_per_hour ;;
    description: "Exceptional matters fee flat"
  }

  dimension: advance_repayment_fee_per_employee {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.advance_repayment_fee_per_employee ;;
    description: "Advance repayment fee per employee"
  }

  dimension: medical_visit_fee_per_employee {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.medical_visit_fee_per_employee ;;
    description: "Medical visit fee per employee"
  }

  dimension: electronic_safe_payslips_fee_per_employee {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.electronic_safe_payslips_fee_per_employee ;;
    description: "Electronic safe payslips fee"
  }

  dimension: non_automated_lodgement_fee_per_employee {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.non_automated_lodgement_fee_per_employee ;;
    description: "Non automated lodgement fee"
  }

  dimension: china_iit_declaration_fee_per_declaration {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.china_iit_declaration_fee_per_declaration ;;
    description: "China IIT declaration fee per declaration"
  }

  dimension: work_visa_fee_per_visa {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.work_visa_fee_per_visa ;;
    description: "Work visa fee per visa"
  }

  dimension: pricing_plan_fee {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.pricing_plan_fee ;;
    description: "Fee in usd of the pricing plan"
  }

  dimension: salary_fee {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.salary_fee ;;
    description: ""
  }

  dimension: warranty_amount {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.warranty_amount ;;
    description: "Warranty amount for the pricing plan"
  }

  dimension: fee_starter {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.fee_starter ;;
    description: "Fee for handling onboarding pew new employee for an entity"
  }

  dimension: fee_leaver {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.fee_leaver ;;
    description: "Fee for handling termination per employee for an entity"
  }

  dimension: platform_fee {
    type: number
    group_label: "Pricing Values"
    sql: ${TABLE}.platform_fee ;;
    description: "Platform Fee of the breakpoint"
  }

  dimension: employee_service_fee {
    type: number
    group_label: "Platform new pricing"
    sql: ${TABLE}.employee_service_fee ;;
    description: "Employee service fee per active employee. It is part of the new gp pricing strategy"
  }

  dimension: software_fee {
    type: number
    group_label: "Platform new pricing"
    sql: ${TABLE}.software_fee ;;
    description: "Software fee per active employee. It is part of the new gp pricing strategy"
  }

  dimension: fee_per_country {
    type: number
    group_label: "Platform new pricing"
    sql: ${TABLE}.fee_per_country ;;
    description: "Flat fee charged per client per country. It is part of the new gp pricing strategy"
  }

  dimension: is_standard {
    type: yesno
    group_label: "Flags and toggles"
    sql: ${TABLE}.is_standard ;;
    description: ""
  }

  dimension: is_new_pricing {
    type: yesno
    group_label: "Flags and toggles"
    sql: ${TABLE}.is_new_pricing ;;
    description: "TRUE identifies records with new pricing strategy"
  }

  dimension_group: created_at {
    type: time
    group_label: "Date fields"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Time when the pricing breakpoint record was created"
  }

  dimension: creator_email {
    type: string
    group_label: "Pricing Information"
    sql: ${TABLE}.creator_email;;
    description: "Email of the person who applied the pricing to the organization or team"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    label: "Count Pricing ID"
    hidden: no
    type: count
    description: "Count of pricing ID"
    drill_fields: [detail*]
  }

#}

}

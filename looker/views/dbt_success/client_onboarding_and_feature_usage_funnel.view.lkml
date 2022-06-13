view: client_onboarding_and_feature_usage_funnel {
  sql_table_name: "DBT_SUCCESS"."CLIENT_ONBOARDING_AND_FEATURE_USAGE_FUNNEL"
    ;;

  dimension_group: profile_create_date {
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
    sql: ${TABLE}."PROFILE_CREATE_DATE" ;;
  }

  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
  }

  dimension: legal_entity_country_code {
    type: string
    hidden: yes
    sql: ${TABLE}."LEGAL_ENTITY_COUNTRY_CODE" ;;
  }

  dimension: billing_country_code {
    type: string
    sql: ${TABLE}."BILLING_COUNTRY_CODE" ;;
  }

  dimension: industry {
    type: string
    sql: ${TABLE}."INDUSTRY" ;;
  }

  dimension: company_size_segment {
    type: string
    sql: ${TABLE}."COMPANY_SIZE_SEGMENT" ;;
  }

  dimension: company_segment {
    type: string
    sql: ${TABLE}."COMPANY_SEGMENT" ;;
  }

  dimension: cs_customer_tier {
    type: string
    sql: ${TABLE}."CS_CUSTOMER_TIER" ;;
  }

  dimension: csm_username {
    type: string
    sql: ${TABLE}."CSM_USERNAME" ;;
  }

  dimension: d_total_profile {
    type: number
    hidden:  yes
    sql: ${TABLE}."TOTAL_PROFILE" ;;
  }

  dimension: d_user_registered {
    type: number
    hidden:  yes
    sql: ${TABLE}."USER_REGISTERED" ;;
  }

  dimension: d_team_created {
    type: number
    hidden:  yes
    sql: ${TABLE}."TEAM_CREATED" ;;
  }

  dimension: d_user_verified {
    type: number
    hidden:  yes
    sql: ${TABLE}."USER_VERIFIED" ;;
  }

  dimension: d_legal_entity_created {
    type: number
    hidden:  yes
    sql: ${TABLE}."LEGAL_ENTITY_CREATED" ;;
  }

  dimension: d_profile_created {
    type: number
    hidden:  yes
    sql: ${TABLE}."PROFILE_CREATED" ;;
  }

  dimension: d_requested_quote_eor {
    type: number
    hidden:  yes
    sql: ${TABLE}."REQUESTED_QUOTE_EOR" ;;
  }

  dimension: d_signed_sow_eor {
    type: number
    hidden:  yes
    sql: ${TABLE}."SIGNED_SOW_EOR" ;;
  }

  dimension: d_paid_deposit_eor {
    type: number
    hidden:  yes
    sql: ${TABLE}."PAID_DEPOSIT_EOR" ;;
  }

  dimension: d_created_contract_ic {
    type: number
    hidden:  yes
    sql: ${TABLE}."CREATED_CONTRACT_IC" ;;
  }

  dimension: d_added_payment_method_ic {
    type: number
    hidden:  yes
    sql: ${TABLE}."ADDED_PAYMENT_METHOD_IC" ;;
  }

  dimension: d_paid_invoice_ic {
    type: number
    hidden:  yes
    sql: ${TABLE}."PAID_INVOICE_IC" ;;
  }

  dimension: d_used_mass_pay_ic {
    type: number
    hidden:  yes
    sql: ${TABLE}."USED_MASS_PAY_IC" ;;
  }

  ################
  #---MEASURES---#
  ################

  measure: total_profile {
    type: sum
    sql: ${d_total_profile} ;;
    drill_fields: []
  }

  measure: user_registered {
    type: sum
    sql: ${d_user_registered} ;;
    drill_fields: []
  }

  measure: team_created {
    type: sum
    sql: ${d_team_created} ;;
    drill_fields: []
  }

  measure: user_verified {
    type: sum
    sql: ${d_user_verified} ;;
    drill_fields: []
  }

  measure: legal_entity_created {
    type: sum
    sql: ${d_legal_entity_created} ;;
    drill_fields: []
  }

  measure: profile_created {
    type: sum
    sql: ${d_profile_created} ;;
    drill_fields: []
  }

  measure: requested_quote_eor {
    type: sum
    sql: ${d_requested_quote_eor} ;;
    drill_fields: []
  }

  measure: signed_sow_eor {
    type: sum
    sql: ${d_signed_sow_eor} ;;
    drill_fields: []
  }

  measure: paid_deposit_eor {
    type: sum
    sql: ${d_paid_deposit_eor} ;;
    drill_fields: []
  }

  measure: created_contract_ic {
    type: sum
    sql: ${d_created_contract_ic} ;;
    drill_fields: []
  }

   measure: added_payment_method_ic {
    type: sum
    sql: ${d_added_payment_method_ic} ;;
    drill_fields: []
  }

  measure: paid_invoice_ic {
    type: sum
    sql: ${d_paid_invoice_ic} ;;
    drill_fields: []
  }

  measure: used_mass_pay_ic {
    type: sum
    sql: ${d_used_mass_pay_ic} ;;
    drill_fields: []
  }
}

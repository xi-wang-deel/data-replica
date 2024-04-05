view: dim_eors {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.dim_eors
    -- if prod -- analytics.dbt_eor.dim_eors
    ;;

  dimension: billing_legal_entity_id {
    type: number
    sql: ${TABLE}."BILLING_LEGAL_ENTITY_ID" ;;
  }

  dimension: country {
    label: "Country Code"
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: eor_internal_name {
    type: string
    sql: ${TABLE}."EOR_INTERNAL_NAME" ;;
  }

  dimension: eor_email {
    type: string
    sql: ${TABLE}."EOR_EMAIL" ;;
  }

  dimension: eor_id {
    type: number
    sql: ${TABLE}."EOR_ID" ;;
    primary_key: yes
  }

  dimension: eor_name {
    type: string
    sql: ${TABLE}."EOR_NAME" ;;
  }

  dimension: eor_profile_id {
    type: number
    sql: ${TABLE}."EOR_PROFILE_ID" ;;
  }

  dimension: eor_taxdata_id {
    type: number
    sql: ${TABLE}."EOR_TAXDATA_ID" ;;
  }

  dimension: eor_type {
    type: string
    sql: ${TABLE}."EOR_TYPE" ;;
  }

  dimension: first_payroll_end {
    type: number
    sql: ${TABLE}."FIRST_PAYROLL_END" ;;
  }

  dimension: first_payroll_lock {
    type: number
    sql: ${TABLE}."FIRST_PAYROLL_LOCK" ;;
  }

  dimension: has_health_insurance {
    type: string
    sql: ${TABLE}."HAS_HEALTH_INSURANCE" ;;
  }

  dimension: icp_id {
    type: number
    sql: ${TABLE}."ICP_ID" ;;
  }

  dimension: is_affiliate {
    type: yesno
    sql: ${TABLE}."IS_AFFILIATE" ;;
  }

  dimension: is_deel {
    type: yesno
    sql: ${TABLE}."IS_DEEL" ;;
  }

  dimension: is_deposit_accrual_enabled {
    type: yesno
    sql: ${TABLE}."IS_DEPOSIT_ACCRUAL_ENABLED" ;;
  }

  dimension: is_internal {
    type: yesno
    sql: ${TABLE}."IS_INTERNAL" ;;
  }

  dimension: is_invoice_breakdown_enabled {
    type: yesno
    sql: ${TABLE}."IS_INVOICE_BREAKDOWN_ENABLED" ;;
  }

  dimension: last_health_provider_id {
    type: number
    sql: ${TABLE}."LAST_HEALTH_PROVIDER_ID" ;;
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
  }

  dimension: original_eor_management_commission {
    type: number
    sql: ${TABLE}."ORIGINAL_EOR_MANAGEMENT_COMMISSION" ;;
  }

  dimension: pay_day {
    type: number
    sql: ${TABLE}."PAY_DAY" ;;
  }

  dimension: pay_day_type {
    type: string
    sql: ${TABLE}."PAY_DAY_TYPE" ;;
  }

  dimension: payment_due_day {
    type: number
    sql: ${TABLE}."PAYMENT_DUE_DAY" ;;
  }

  dimension: payroll_cycle_type {
    type: string
    sql: ${TABLE}."PAYROLL_CYCLE_TYPE" ;;
  }

  dimension: quote_currency {
    type: string
    sql: ${TABLE}."QUOTE_CURRENCY" ;;
  }

  dimension: second_payroll_lock {
    type: number
    sql: ${TABLE}."SECOND_PAYROLL_LOCK" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: core_ops_country_owner_name {
    type: string
    sql: ${TABLE}."CORE_OPS_COUNTRY_OWNER_NAME" ;;
  }

  dimension: core_ops_country_owner_email {
    type: string
    sql: ${TABLE}."CORE_OPS_COUNTRY_OWNER_EMAIL" ;;
  }

  dimension: is_enabled {
    type: yesno
    group_label: "General Info"
    label: "Enabled for quotes"
    sql: ${TABLE}."IS_ENABLED" ;;
  }

  dimension: has_work_visa {
    type: yesno
    group_label: "General Info"
    label: "Supports work visa"
    sql: ${TABLE}."HAS_WORK_VISA" ;;
  }

  dimension: is_countersign_enabled {
    type: yesno
    group_label: "General Info"
    label: "Amendment autocountersign"
      sql: ${TABLE}."IS_COUNTERSIGN_ENABLED" ;;
  }

  dimension: is_auto_quote_validation_enabled {
    type: yesno
    group_label: "General Info"
    label: "Is Quote Automation Enabled"
      sql: ${TABLE}."IS_AUTO_QUOTE_VALIDATION_ENABLED" ;;
  }

  dimension: health_insurance_status {
    type: string
    group_label: "General Info"
    label: "Health insurance Status"
    sql: ${TABLE}."HEALTH_INSURANCE_STATUS" ;;
  }

  dimension: signatory_position {
    type: string
    group_label: "General Info"
    label: "Signatory's position at the Entity"
    sql: ${TABLE}."SIGNATORY_POSITION" ;;
  }

  dimension: signer_name_on_sow_and_ea {
    type: string
    group_label: "General Info"
    label: "Signer Name on SOW and EA"
    sql: ${TABLE}."SIGNER_NAME_ON_SOW_AND_EA" ;;
  }

  dimension: icp_name {
    type: string
    group_label: "General Info"
    label: "ICP Name"
    sql: ${TABLE}."ICP_NAME" ;;
  }

  dimension: sample_ea_file_name {
    type: string
    group_label: "General Info"
    label: "Sample EA File"
    sql: ${TABLE}."SAMPLE_EA_FILE_NAME" ;;
  }

  dimension: eor_state {
    type: string
    group_label: "Address"
    label: "EOR State"
    sql: ${TABLE}."EOR_STATE" ;;
  }

  dimension: eor_city {
    type: string
    group_label: "Address"
    label: "EOR City"
    sql: ${TABLE}."EOR_CITY" ;;
  }

  dimension: eor_address {
    type: string
    group_label: "Address"
    label: "EOR Address"
    sql: ${TABLE}."EOR_ADDRESS" ;;
  }

  dimension: eor_zip {
    type: string
    group_label: "Address"
    label: "EOR ZIP"
    sql: ${TABLE}."EOR_ZIP" ;;
  }

  dimension: eor_legal_name {
    type: string
    group_label: "Legal Entity"
    label: "Entity Name"
    sql: ${TABLE}."EOR_LEGAL_NAME" ;;
  }

  dimension: legal_entity_phone_number {
    type: string
    group_label: "Legal Entity"
    label: "Entity Phone Number"
    sql: ${TABLE}."LEGAL_ENTITY_PHONE_NUMBER" ;;
  }

  dimension: legal_entity_registration_number {
    type: string
    group_label: "Legal Entity"
    label: "Entity Registration Number"
    sql: ${TABLE}."LEGAL_ENTITY_REGISTRATION_NUMBER" ;;
  }

  dimension: legal_entity_vat_id {
    type: string
    group_label: "Legal Entity"
    label: "Entity VAT ID"
    sql: ${TABLE}."LEGAL_ENTITY_VAT_ID" ;;
  }

  dimension: billing_legal_entity_name {
    type: string
    group_label: "Billing Legal Entity"
    label: "Billing Entity Name"
    sql: ${TABLE}."BILLING_LEGAL_ENTITY_NAME" ;;
  }

  dimension: country_of_incorporation {
    type: string
    sql: ${TABLE}."COUNTRY_OF_INCORPORATION" ;;
  }

  dimension_group: auto_quote_validation_enabled_at {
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
    sql: ${TABLE}.auto_quote_validation_enabled_at ;;
    description: "Timestamp at which the Quote Validation has been enabled."
  }

  ############ MEASURES  #####################

  measure: count {
    type: count
    drill_fields: [eor_legal_name, eor_name]
  }
}

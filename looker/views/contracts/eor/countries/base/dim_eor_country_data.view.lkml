view: dim_eor_country_data {
  sql_table_name:
    -- if dev -- dev_analytics.eor.dim_eor_country_data
    -- if prod -- analytics.eor.dim_eor_country_data
    ;;

  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }

  dimension: country_data_id {
    type: number
    primary_key: yes
    hidden: yes
    sql: ${TABLE}."COUNTRY_DATA_ID" ;;
  }

  dimension: country_owner_email {
    type: string
    sql: ${TABLE}."COUNTRY_OWNER_EMAIL" ;;
  }

  dimension_group: created {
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: hiring_guide_country_name {
    type: string
    sql: ${TABLE}."HIRING_GUIDE_COUNTRY_NAME" ;;
  }

  dimension: insurance_fee {
    type: number
    sql: ${TABLE}."INSURANCE_FEE" ;;
  }

  dimension: max_day_work_hours {
    type: number
    sql: ${TABLE}."MAX_DAY_WORK_HOURS" ;;
  }

  dimension: max_holidays_yearly_rollover {
    type: number
    sql: ${TABLE}."MAX_HOLIDAYS_YEARLY_ROLLOVER" ;;
  }

  dimension: max_probation {
    type: number
    sql: ${TABLE}."MAX_PROBATION" ;;
  }

  dimension: max_salary {
    type: number
    sql: ${TABLE}."MAX_SALARY" ;;
  }

  dimension: max_sick_days {
    type: number
    sql: ${TABLE}."MAX_SICK_DAYS" ;;
  }

  dimension: max_week_work_days {
    type: number
    sql: ${TABLE}."MAX_WEEK_WORK_DAYS" ;;
  }

  dimension: min_holiday {
    type: number
    sql: ${TABLE}."MIN_HOLIDAY" ;;
  }

  dimension: min_probation {
    type: number
    sql: ${TABLE}."MIN_PROBATION" ;;
  }

  dimension: min_salary {
    type: number
    sql: ${TABLE}."MIN_SALARY" ;;
  }

  dimension: min_sick_days {
    type: number
    sql: ${TABLE}."MIN_SICK_DAYS" ;;
  }

  dimension: onboarding_time_frame {
    type: number
    sql: ${TABLE}."ONBOARDING_TIME_FRAME" ;;
  }

  dimension: standard_day_work_hours {
    type: number
    sql: ${TABLE}."STANDARD_DAY_WORK_HOURS" ;;
  }

  dimension: standard_week_work_days {
    type: number
    sql: ${TABLE}."STANDARD_WEEK_WORK_DAYS" ;;
  }

  dimension: start_date_buffer {
    type: number
    sql: ${TABLE}."START_DATE_BUFFER" ;;
  }

  dimension_group: updated {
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: expected_registration_date_offset_in_days {
    type: number
    sql: ${TABLE}."EXPECTED_REGISTRATION_DATE_OFFSET_IN_DAYS" ;;
  }

  dimension: min_part_time_probation {
    type: number
    sql: ${TABLE}."MIN_PART_TIME_PROBATION" ;;
  }

  dimension: max_part_time_probation {
    type: number
    sql: ${TABLE}."MAX_PART_TIME_PROBATION" ;;
  }

  dimension: vat_percentage {
    type: number
    sql: ${TABLE}."VAT_PERCENTAGE" ;;
  }

  dimension: min_part_time_holiday {
    type: number
    sql: ${TABLE}."MIN_PART_TIME_HOLIDAY" ;;
  }

  dimension: maximum_limitation {
    type: number
    sql: ${TABLE}."MAXIMUM_LIMITATION" ;;
  }

  dimension: min_part_time_holiday_type {
    type: string
    sql: ${TABLE}."MIN_PART_TIME_HOLIDAY_TYPE" ;;
  }

  dimension: definite_contract {
    type: string
    sql: ${TABLE}."DEFINITE_CONTRACT" ;;
  }

  dimension: adjustments_information_box {
    type: string
    sql: ${TABLE}."ADJUSTMENTS_INFORMATION_BOX" ;;
  }

  dimension: holidays_rollover_type {
    type: string
    sql: ${TABLE}."HOLIDAYS_ROLLOVER_TYPE" ;;
  }

  dimension: expected_registration_date_rule_type {
    type: string
    sql: ${TABLE}."EXPECTED_REGISTRATION_DATE_RULE_TYPE" ;;
  }

  dimension: supported_foreign_currencies {
    type: string
    sql: ${TABLE}."SUPPORTED_FOREIGN_CURRENCIES" ;;
    description: "Foreign currencies that are supported in the country as in country settings"
  }
  
  dimension: is_fx_currency_allowed {
    type: yesno
    sql: ${TABLE}."IS_FX_CURRENCY_ALLOWED" ;;
    description: "Flag indicating if foreign currency are allowed in the country as in country settings"
  }

  dimension: is_change_request_limited_to_vacations {
    type: yesno
    sql: ${TABLE}."IS_CHANGE_REQUEST_LIMITED_TO_VACATIONS" ;;
  }

  dimension: has_tax_info_review_disabled {
    type: yesno
    sql: ${TABLE}."HAS_TAX_INFO_REVIEW_DISABLED" ;;
    description: "Flag indicating if the country has tax info review automated (yes) in country settings"
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }

  dimension: is_reduction_allowed {
    type: yesno
    sql: ${TABLE}."IS_REDUCTION_ALLOWED" ;;
  }

  dimension: is_incentive_plan_allowed {
    type: yesno
    sql: ${TABLE}.is_incentive_plan_allowed ;;
    description: "Flag indicating whether or not incentive plan is allowed"
  }

  dimension: same_month_payment {
    type: string
    sql: ${TABLE}."SAME_MONTH_PAYMENT" ;;
  }

  dimension: compliance_docs_review_lead_time {
    type: number
    sql: ${TABLE}."COMPLIANCE_DOCS_REVIEW_LEAD_TIME" ;;
  }

  dimension: additional_info_review_lead_time {
    type: number
    sql: ${TABLE}."ADDITIONAL_INFO_REVIEW_LEAD_TIME" ;;
  }

  dimension: ea_signing_lead_time {
    type: number
    sql: ${TABLE}."EA_SIGNING_LEAD_TIME" ;;
  }

  dimension: one_off_payment_buffer {
    type: number
    sql: ${TABLE}."ONE_OFF_PAYMENT_BUFFER" ;;
  }

  dimension: odp_payroll_processing_sla {
    type: number
    sql: ${TABLE}."ODP_PAYROLL_PROCESSING_SLA" ;;
    description: "On-demand payroll SLAs for processing payroll in specific country in days"
  }

  dimension: odp_payment_processing_sla {
    type: number
    sql: ${TABLE}."ODP_PAYMENT_PROCESSING_SLA" ;;
    description: "On-demand payroll SLAs for processing payment in specific country in days"
  }

  dimension: odp_payment_settlement_sla {
    type: number
    sql: ${TABLE}."ODP_PAYMENT_SETTLEMENT_SLA" ;;
    description: "On-demand payroll SLAs for settling payment in specific country in days"
  }

  dimension: life_insurance_fee_usd {
    group_label: "Benefit details"
    type: number
    value_format_name: usd
    sql: ${TABLE}.life_insurance_fee_usd ;;
    description: "Life insurance benefit fee in USD"
  }

  dimension: healthcare_fee_usd {
    group_label: "Benefit details"
    type: number
    value_format_name: usd
    sql: ${TABLE}.healthcare_fee_usd ;;
    description: "Healthcare benefit fee in USD"
  }

  dimension: pension_fee_usd {
    group_label: "Benefit details"
    type: number
    value_format_name: usd
    sql: ${TABLE}.pension_fee_usd ;;
    description: "Pension benefit fee in USD"
  }

  dimension: meal_voucher_fee_usd {
    group_label: "Benefit details"
    type: number
    value_format_name: usd
    sql: ${TABLE}.meal_voucher_fee_usd ;;
    description: "Meal voucher benefit fee in USD"
  }
}

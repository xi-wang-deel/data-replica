view: sorted_business {
  sql_table_name: "DBT_SORTED_PUBLIC"."SORTED_BUSINESS"
    ;;

  dimension: address {
    type: string
    sql: ${TABLE}."ADDRESS" ;;
  }

  dimension: assigned_tax_advisor_id {
    type: string
    sql: ${TABLE}."ASSIGNED_TAX_ADVISOR_ID" ;;
  }

  dimension: business_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."BUSINESS_ID" ;;
  }

  dimension: business_legal_type {
    type: string
    sql: ${TABLE}."BUSINESS_LEGAL_TYPE" ;;
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}."COMPANY_NAME" ;;
  }

  dimension: completed_onboarding_steps {
    type: string
    sql: ${TABLE}."COMPLETED_ONBOARDING_STEPS" ;;
  }

  dimension: country_code {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY_CODE" ;;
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

  dimension: default_currency {
    type: string
    sql: ${TABLE}."DEFAULT_CURRENCY" ;;
  }

  dimension: default_vat_exemption_paragraph {
    type: string
    sql: ${TABLE}."DEFAULT_VAT_EXEMPTION_PARAGRAPH" ;;
  }

  dimension: finished_onboarding {
    type: yesno
    sql: ${TABLE}."FINISHED_ONBOARDING" ;;
  }

  dimension: is_self_employed_before_registration_year {
    type: yesno
    sql: ${TABLE}."IS_SELF_EMPLOYED_BEFORE_REGISTRATION_YEAR" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: new_tax_advisor_assigned {
    type: yesno
    sql: ${TABLE}."NEW_TAX_ADVISOR_ASSIGNED" ;;
  }

  dimension: override_email_for_reports {
    type: string
    sql: ${TABLE}."OVERRIDE_EMAIL_FOR_REPORTS" ;;
  }

  dimension: owning_user_id {
    type: number
    sql: ${TABLE}."OWNING_USER_ID" ;;
  }

  dimension: profession {
    type: string
    sql: ${TABLE}."PROFESSION" ;;
  }

  dimension: referral_code_received {
    type: string
    sql: ${TABLE}."REFERRAL_CODE_RECEIVED" ;;
  }

  dimension: referral_code_sent {
    type: string
    sql: ${TABLE}."REFERRAL_CODE_SENT" ;;
  }

  dimension: registered_tax_state {
    type: string
    sql: ${TABLE}."REGISTERED_TAX_STATE" ;;
  }

  dimension: report_vat_when_no_relevant_income_as_small_business_owner {
    type: yesno
    sql: ${TABLE}."REPORT_VAT_WHEN_NO_RELEVANT_INCOME_AS_SMALL_BUSINESS_OWNER" ;;
  }

  dimension: saltedge_customer_id {
    type: string
    sql: ${TABLE}."SALTEDGE_CUSTOMER_ID" ;;
  }

  dimension_group: self_employment_end {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."SELF_EMPLOYMENT_END_DATE" ;;
  }

  dimension_group: self_employment_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."SELF_EMPLOYMENT_START_DATE" ;;
  }

  dimension: show_tax_credit {
    type: yesno
    sql: ${TABLE}."SHOW_TAX_CREDIT" ;;
  }

  dimension: stripe_customer_id {
    type: string
    sql: ${TABLE}."STRIPE_CUSTOMER_ID" ;;
  }

  dimension: tax_needs_onboarding_question {
    type: string
    sql: ${TABLE}."TAX_NEEDS_ONBOARDING_QUESTION" ;;
  }

  dimension: tax_number {
    type: string
    sql: ${TABLE}."TAX_NUMBER" ;;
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

  dimension: vat_number {
    type: string
    sql: ${TABLE}."VAT_NUMBER" ;;
  }

  dimension_group: vat_reports_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."VAT_REPORTS_START_DATE" ;;
  }

  dimension: was_tax_registration_dismissed {
    type: yesno
    sql: ${TABLE}."WAS_TAX_REGISTRATION_DISMISSED" ;;
  }

  dimension_group: zm_report_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ZM_REPORT_START_DATE" ;;
  }

  measure: count {
    label: "Count Distinct Businesses"
    type: count
    drill_fields: [company_name, name]
  }
}

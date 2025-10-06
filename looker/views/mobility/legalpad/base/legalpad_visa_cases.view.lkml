view: legalpad_visa_cases {
    sql_table_name:
        -- if dev -- dev_analytics.mobility.legalpad_visa_cases
        -- if prod -- analytics.mobility.legalpad_visa_cases
    ;;

  dimension: account_executive_id {
    type: string
    sql: ${TABLE}."ACCOUNT_EXECUTIVE_ID" ;;
  }

  dimension: active_case {
    type: yesno
    sql: ${TABLE}."ACTIVE_CASE" ;;
  }

  dimension: app1_id {
    type: string
    sql: ${TABLE}."APP1_ID" ;;
  }

  dimension: app2_account_gdrive_url {
    type: string
    sql: ${TABLE}."APP2_ACCOUNT_GDRIVE_URL" ;;
  }

  dimension: app2_case_gdrive_url {
    type: string
    sql: ${TABLE}."APP2_CASE_GDRIVE_URL" ;;
  }

  dimension: app2_case_page_url {
    type: string
    sql: ${TABLE}."APP2_CASE_PAGE_URL" ;;
  }

  dimension: app2_case_status {
    type: string
    sql: ${TABLE}."APP2_CASE_STATUS" ;;
  }

  dimension: primary_product_type {
    type: string
    sql: ${TABLE}."PRIMARY_PRODUCT_TYPE" ;;
  }

  dimension: app2_contact_gdrive_url {
    type: string
    sql: ${TABLE}."APP2_CONTACT_GDRIVE_URL" ;;
  }

  dimension: app2_id {
    type: string
    sql: ${TABLE}."APP2_ID" ;;
  }

  dimension: beneficiary_email {
    type: string
    sql: ${TABLE}."BENEFICIARY_EMAIL" ;;
  }

  dimension: beneficiary_first_name {
    type: string
    sql: ${TABLE}."BENEFICIARY_FIRST_NAME" ;;
  }

  dimension: beneficiary_id {
    type: string
    sql: ${TABLE}."BENEFICIARY_ID" ;;
  }

  dimension: beneficiary_last_name {
    type: string
    sql: ${TABLE}."BENEFICIARY_LAST_NAME" ;;
  }

  dimension: beneficiary_name {
    type: string
    sql: ${TABLE}."BENEFICIARY_NAME" ;;
  }

  dimension: beneficiary_type {
    type: string
    sql: ${TABLE}."BENEFICIARY_TYPE" ;;
  }

  dimension: case_age_days {
    type: number
    sql: ${TABLE}."CASE_AGE_DAYS" ;;
  }

  dimension_group: case_approval {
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
    sql: ${TABLE}."CASE_APPROVAL_DATE" ;;
  }

  dimension_group: case_closed {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CASE_CLOSED_DATE" ;;
  }

  dimension_group: case_create {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CASE_CREATE_DATE";;
  }

  dimension: case_els_id {
    type: string
    sql: ${TABLE}."CASE_ELS_ID" ;;
  }

  dimension_group: case_handoff_to_finance {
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
    sql: ${TABLE}."CASE_HANDOFF_TO_FINANCE_DATE" ;;
  }

  dimension: case_incentive_points_earned {
    type: number
    sql: ${TABLE}."CASE_INCENTIVE_POINTS_EARNED" ;;
  }

  dimension: case_is_not_prem {
    type: yesno
    sql: ${TABLE}."CASE_IS_NOT_PREM" ;;
  }

  dimension: case_last_action {
    type: string
    sql: ${TABLE}."CASE_LAST_ACTION" ;;
  }

  dimension_group: case_last_action {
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
    sql: ${TABLE}."CASE_LAST_ACTION_DATE" ;;
  }

  dimension: case_number {
    type: string
    sql: ${TABLE}."CASE_NUMBER" ;;
  }

  dimension: case_owner {
    type: string
    sql: ${TABLE}."CASE_OWNER" ;;
  }

  dimension: case_owner_id {
    type: string
    sql: ${TABLE}."CASE_OWNER_ID" ;;
  }

  dimension: case_priority {
    type: string
    sql: ${TABLE}."CASE_PRIORITY" ;;
  }

  dimension: case_processing_type {
    type: string
    sql: ${TABLE}."CASE_PROCESSING_TYPE" ;;
  }

  dimension: case_product_id {
    type: string
    sql: ${TABLE}."CASE_PRODUCT_ID" ;;
  }

  dimension_group: case_production_end {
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
    sql: ${TABLE}."CASE_PRODUCTION_END_DATE" ;;
  }

  dimension_group: case_production_start {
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
    sql: ${TABLE}."CASE_PRODUCTION_START_DATE" ;;
  }

  dimension: case_stage {
    type: string
    sql: ${TABLE}."CASE_STAGE" ;;
  }

  dimension: case_status {
    type: string
    sql: ${TABLE}."CASE_STATUS" ;;
  }

  dimension: case_subject {
    type: string
    sql: ${TABLE}."CASE_SUBJECT" ;;
  }

  dimension: case_substage {
    type: string
    sql: ${TABLE}."CASE_SUBSTAGE" ;;
  }

  dimension: case_onboarding_substage {
    type: string
    sql: ${TABLE}."CASE_ONBOARDING_SUBSTAGE" ;;
  }

  dimension: case_display_substage {
    type: string
    sql: ${TABLE}."CASE_DISPLAY_SUBSTAGE" ;;
  }

  dimension: case_type {
    type: string
    sql: ${TABLE}."CASE_TYPE" ;;
  }

  dimension: company_contact_email {
    type: string
    sql: ${TABLE}."COMPANY_CONTACT_EMAIL" ;;
  }

  dimension: company_contact_first_name {
    type: string
    sql: ${TABLE}."COMPANY_CONTACT_FIRST_NAME" ;;
  }

  dimension: company_contact_id {
    type: string
    sql: ${TABLE}."COMPANY_CONTACT_ID" ;;
  }

  dimension: company_contact_last_name {
    type: string
    sql: ${TABLE}."COMPANY_CONTACT_LAST_NAME" ;;
  }

  dimension: company_contact_name {
    type: string
    sql: ${TABLE}."COMPANY_CONTACT_NAME" ;;
  }

  dimension: company_contact_phone {
    type: string
    sql: ${TABLE}."COMPANY_CONTACT_PHONE" ;;
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}."COMPANY_NAME" ;;
  }

  dimension: els_email {
    type: string
    sql: ${TABLE}."ELS_EMAIL" ;;
  }

  dimension: els_firstname {
    type: string
    sql: ${TABLE}."ELS_FIRSTNAME" ;;
  }

  dimension: els_lastname {
    type: string
    sql: ${TABLE}."ELS_LASTNAME" ;;
  }

  dimension: els_name {
    type: string
    sql: ${TABLE}."ELS_NAME" ;;
  }

  dimension: beneficiary_birth_country {
    type: string
    sql: ${TABLE}.beneficiary_birth_country ;;
  }

  dimension: spouse_birth_country {
    type: string
    sql: ${TABLE}.spouse_birth_country ;;
  }

  dimension: engaged_attorney_id {
    type: string
    sql: ${TABLE}."ENGAGED_ATTORNEY_ID" ;;
  }

  dimension: engaged_attorney_name {
    type: string
    sql: ${TABLE}."ENGAGED_ATTORNEY_NAME" ;;
  }

  dimension: intakes_case {
    type: yesno
    sql: ${TABLE}."INTAKES_CASE" ;;
  }

  dimension: is_on_hold {
    type: yesno
    sql: ${TABLE}."IS_ON_HOLD" ;;
  }

  dimension: is_owned_by_immigration_specialist {
    type: yesno
    sql: ${TABLE}."IS_OWNED_BY_IMMIGRATION_SPECIALIST" ;;
  }

  dimension: ism_id {
    type: string
    sql: ${TABLE}."ISM_ID" ;;
    drill_fields: [detail*]
  }

  dimension: ism_name {
    type: string
    sql: ${TABLE}."ISM_NAME" ;;
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension: sf_case_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."SF_CASE_ID" ;;
  }

  dimension: production_case {
    type: string
    sql: ${TABLE}."PRODUCTION_CASE" ;;
  }

  dimension: rfe_case {
    type: string
    sql: ${TABLE}."RFE_CASE" ;;
  }

  dimension: stage_order {
    type: string
    sql: ${TABLE}."STAGE_ORDER" ;;
  }

  dimension: case_production_time {
    type: number
    sql: ${TABLE}."CASE_PRODUCTION_TIME" ;;
  }

  dimension: is_within_production_sla {
    type: string
    sql: ${TABLE}."IS_WITHIN_PRODUCTION_SLA" ;;
  }

  dimension: is_fast_track {
    type: string
    sql:  ${TABLE}."IS_FAST_TRACK" ;;
  }


  dimension: outgoing_uscis_receipt_number {
    type: string
    sql:  ${TABLE}.outgoing_uscis_receipt_number ;;
  }

  dimension: immigration_documents_url {
    type: string
    sql:  ${TABLE}.immigration_documents_url ;;
  }

  dimension_group: entered_assigned_date {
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
    sql: ${TABLE}."entered_assigned_date" ;;
  }

  dimension_group: entered_case_strategy_date {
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
    sql: ${TABLE}.entered_case_strategy_date ;;
  }

  dimension_group: entered_draft_client_review_date {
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
    sql: ${TABLE}.entered_draft_client_review_date ;;
  }

  dimension_group: entered_ready_for_assignment_date {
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
    sql: ${TABLE}.entered_ready_for_assignment_date ;;
  }

  dimension_group: entered_intakes_date {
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
    sql: ${TABLE}.entered_intakes_date ;;
  }

  dimension_group: entered_forms_sent_date {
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
    sql: ${TABLE}.entered_forms_sent_date ;;
  }

  dimension_group: entered_in_progress_drafting_date {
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
    sql: ${TABLE}.entered_in_progress_drafting_date ;;
  }

  dimension_group: priority {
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
    sql: ${TABLE}.priority_date ;;
  }

  dimension_group: an_validity_start {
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
    sql: ${TABLE}.an_validity_start_date ;;
  }

  dimension_group: outgoing_visa_expiry {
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
    sql: ${TABLE}.outgoing_visa_expiry_date ;;
  }


  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: sum_met_sla {
    type: sum
    sql: case when ${is_within_production_sla} = 'TRUE' then 1 else 0 end;;
    drill_fields: [detail*]
  }

  measure: sum_in_production {
    type: sum
    sql: case when ${case_production_end_date} is null and ${case_production_start_date} IS NOT NULL then 1 else 0 end;;
    drill_fields: [detail*]
  }

  measure: sum_completed_production {
    type: sum
    sql: case when ${case_production_end_date} is not null and ${case_production_start_date} IS NOT NULL then 1 else 0 end;;
    drill_fields: [detail*]
  }

  measure: met_sla_rate {
    type: number
    value_format_name: percent_2
    sql: nullif(${sum_met_sla},0) / nullif(${sum_completed_production},0);;
    drill_fields: [detail*]
  }

  measure: avg_production_days {
    type: average
    value_format_name: decimal_1
    sql: ${case_production_time};;
    drill_fields: [detail*]
  }

  measure: median_production_days {
    type: median
    sql: ${case_production_time};;
    drill_fields: [detail*]
  }

  # ----- Sets of fields for drilling ------
  set: detail {
    fields: [
      beneficiary_name,
      company_name,
      case_subject,
      case_type,
      case_owner,
      engaged_attorney_name,
      case_stage,
      case_substage,
      case_production_time
    ]
  }
}

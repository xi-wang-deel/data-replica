view: fact_opportunities {
  sql_table_name: "DBT_SALES"."FACT_OPPORTUNITIES"
    ;;

  dimension_group: account_created {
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
    sql: CAST(${TABLE}."ACCOUNT_CREATED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: account_industry {
    type: string
    sql: ${TABLE}."ACCOUNT_INDUSTRY" ;;
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
  }

  dimension: account_owner_id {
    type: string
    sql: ${TABLE}."ACCOUNT_OWNER_ID" ;;
  }

  dimension: account_sdr_owner {
    type: string
    sql: ${TABLE}."ACCOUNT_SDR_OWNER" ;;
  }

  dimension: account_type {
    type: string
    sql: ${TABLE}."ACCOUNT_TYPE" ;;
  }

  dimension: billing_country_code {
    type: string
    sql: ${TABLE}."BILLING_COUNTRY_CODE" ;;
  }

  dimension_group: client_first_payment {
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
    sql: ${TABLE}."CLIENT_FIRST_PAYMENT_DATE" ;;
  }

  dimension_group: close {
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
    sql: ${TABLE}."CLOSE_DATE" ;;
  }

  dimension: closed_lost_competitor_list {
    type: string
    sql: ${TABLE}."CLOSED_LOST_COMPETITOR_LIST" ;;
  }

  dimension: closed_won_competitor_list {
    type: string
    sql: ${TABLE}."CLOSED_WON_COMPETITOR_LIST" ;;
  }

  dimension: company_segment {
    type: string
    sql: ${TABLE}."COMPANY_SEGMENT" ;;
  }

  dimension: company_size_segment {
    type: string
    sql: ${TABLE}."COMPANY_SIZE_SEGMENT" ;;
  }

  dimension: contractor_pricing {
    type: number
    sql: ${TABLE}."CONTRACTOR_PRICING" ;;
  }

  dimension_group: converted {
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
    sql: ${TABLE}."CONVERTED_DATE" ;;
  }

  dimension: cs_customer_tier {
    type: string
    sql: ${TABLE}."CS_CUSTOMER_TIER" ;;
  }

  dimension: csm_id {
    type: string
    sql: ${TABLE}."CSM_ID" ;;
  }

  dimension: deel_organization_id {
    type: string
    sql: ${TABLE}."DEEL_ORGANIZATION_ID" ;;
  }

  dimension: demo_booked {
    type: number
    sql: ${TABLE}."DEMO_BOOKED" ;;
  }

  dimension: demo_closed {
    type: number
    sql: ${TABLE}."DEMO_CLOSED" ;;
  }

  dimension: demo_completed {
    type: number
    sql: ${TABLE}."DEMO_COMPLETED" ;;
  }

  dimension: demo_converted {
    type: number
    sql: ${TABLE}."DEMO_CONVERTED" ;;
  }

  dimension: demo_form_submitted {
    type: number
    sql: ${TABLE}."DEMO_FORM_SUBMITTED" ;;
  }

  dimension: eor_partner {
    type: string
    sql: ${TABLE}."EOR_PARTNER" ;;
  }

  dimension: eor_pricing {
    type: number
    sql: ${TABLE}."EOR_PRICING" ;;
  }

  dimension: expected_contractors {
    type: number
    sql: ${TABLE}."EXPECTED_CONTRACTORS" ;;
  }

  dimension: expected_ftes {
    type: number
    sql: ${TABLE}."EXPECTED_FTES" ;;
  }

  dimension: expected_shield {
    type: number
    sql: ${TABLE}."EXPECTED_SHIELD" ;;
  }

  dimension: experience_owner {
    type: string
    sql: ${TABLE}."EXPERIENCE_OWNER" ;;
  }

  dimension_group: first_demo {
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
    sql: ${TABLE}."FIRST_DEMO_DATE" ;;
  }

  dimension: fiscal {
    type: string
    sql: ${TABLE}."FISCAL" ;;
  }

  dimension: is_closed {
    type: yesno
    sql: ${TABLE}."IS_CLOSED" ;;
  }

  dimension: is_converted {
    type: yesno
    sql: ${TABLE}."IS_CONVERTED" ;;
  }

  dimension: is_won {
    type: yesno
    sql: ${TABLE}."IS_WON" ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension: lead_country_code {
    type: string
    sql: ${TABLE}."LEAD_COUNTRY_CODE" ;;
  }

  dimension_group: lead_created {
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
    sql: CAST(${TABLE}."LEAD_CREATED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: lead_email {
    type: string
    sql: ${TABLE}."LEAD_EMAIL" ;;
  }

  dimension: lead_id {
    type: string
    sql: ${TABLE}."LEAD_ID" ;;
  }

  dimension: lead_industry {
    type: string
    sql: ${TABLE}."LEAD_INDUSTRY" ;;
  }

  dimension: lead_name {
    type: string
    sql: ${TABLE}."LEAD_NAME" ;;
  }

  dimension: lead_source {
    type: string
    sql: ${TABLE}."LEAD_SOURCE" ;;
  }

  dimension: loss_reason {
    type: string
    sql: ${TABLE}."LOSS_REASON" ;;
  }

  dimension: no_of_contractors {
    type: string
    sql: ${TABLE}."NO_OF_CONTRACTORS" ;;
  }

  dimension_group: no_show {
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
    sql: ${TABLE}."NO_SHOW_DATE" ;;
  }

  dimension: offered_platform {
    type: string
    sql: ${TABLE}."OFFERED_PLATFORM" ;;
  }

  dimension_group: onboarding_completed {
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
    sql: ${TABLE}."ONBOARDING_COMPLETED_DATE" ;;
  }

  dimension_group: onboarding_start {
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
    sql: ${TABLE}."ONBOARDING_START_DATE" ;;
  }

  dimension: opp_lead_source {
    type: string
    sql: ${TABLE}."OPP_LEAD_SOURCE" ;;
  }

  dimension_group: opportunity_created {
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
    sql: CAST(${TABLE}."OPPORTUNITY_CREATED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension: opportunity_name {
    type: string
    sql: ${TABLE}."OPPORTUNITY_NAME" ;;
  }

  dimension: opportunity_owner_id {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_ID" ;;
  }

  dimension: opportunity_sdr_owner {
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER" ;;
  }

  dimension: partner_ref_code {
    type: string
    sql: ${TABLE}."PARTNER_REF_CODE" ;;
  }

  dimension: probability {
    type: number
    sql: ${TABLE}."PROBABILITY" ;;
  }

  dimension: ready_for_onboarding {
    type: yesno
    sql: ${TABLE}."READY_FOR_ONBOARDING" ;;
  }

  dimension: source {
    type: string
    sql: ${TABLE}."SOURCE" ;;
  }

  dimension: specialities {
    type: string
    sql: ${TABLE}."SPECIALITIES" ;;
  }

  dimension: stage_name {
    type: string
    sql: ${TABLE}."STAGE_NAME" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: unqualified_reason {
    type: string
    sql: ${TABLE}."UNQUALIFIED_REASON" ;;
  }

############
# MEASURES #
############
  measure: count {
    type: count
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
  }

  measure: closed {
    type: sum
    sql:
    CASE WHEN
    ${is_closed} = true
    then 1 else 0 end ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
  }

  measure: closed_won {
    type: sum
    sql:
    CASE WHEN
    ${is_closed} = true
    and ${is_won} = true
    then 1 else 0 end ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
  }

  measure: closed_won_rate {
    type: number
    value_format_name: percent_2
    sql: ${closed_won}/nullif(${closed},0) ;;
    drill_fields: [account_name, lead_name, opportunity_name, stage_name]
  }
}

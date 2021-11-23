view: fact_opportunities {
  sql_table_name: "DBT_SALES"."FACT_OPPORTUNITIES"
    ;;

  dimension: lead_id {
    type: string
    sql: ${TABLE}."LEAD_ID" ;;
  }

  dimension_group: lead_created_date {
    type: time
    sql: ${TABLE}."LEAD_CREATED_DATE" ;;
  }

  dimension: lead_owner_id {
    type: string
    sql: ${TABLE}."LEAD_OWNER_ID" ;;
  }

  dimension: lead_sdr_owner {
    type: string
    sql: ${TABLE}."LEAD_SDR_OWNER" ;;
  }

  dimension: lead_email {
    type: string
    sql: ${TABLE}."LEAD_EMAIL" ;;
  }

  dimension: lead_name {
    type: string
    sql: ${TABLE}."LEAD_NAME" ;;
  }

  dimension: lead_industry {
    type: string
    sql: ${TABLE}."LEAD_INDUSTRY" ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension: lead_country_code {
    type: string
    sql: ${TABLE}."LEAD_COUNTRY_CODE" ;;
  }

  dimension: no_of_contractors {
    type: string
    sql: ${TABLE}."NO_OF_CONTRACTORS" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: unqualified_reason {
    type: string
    sql: ${TABLE}."UNQUALIFIED_REASON" ;;
  }

  dimension: no_show_date {
    type: date
    sql: ${TABLE}."NO_SHOW_DATE" ;;
  }

  dimension: is_converted {
    type: string
    sql: ${TABLE}."IS_CONVERTED" ;;
  }

  dimension: converted_date {
    type: date
    sql: ${TABLE}."CONVERTED_DATE" ;;
  }

  dimension: demo_form_submitted {
    type: number
    sql: ${TABLE}."DEMO_FORM_SUBMITTED" ;;
  }

  dimension: demo_booked {
    type: number
    sql: ${TABLE}."DEMO_BOOKED" ;;
  }

  dimension: demo_completed {
    type: number
    sql: ${TABLE}."DEMO_COMPLETED" ;;
  }

  dimension: demo_converted {
    type: number
    sql: ${TABLE}."DEMO_CONVERTED" ;;
  }

  dimension: demo_closed {
    type: number
    sql: ${TABLE}."DEMO_CLOSED" ;;
  }

  dimension: lead_source {
    type: string
    sql: ${TABLE}."LEAD_SOURCE" ;;
  }

  dimension: opp_lead_source {
    type: string
    sql: ${TABLE}."OPP_LEAD_SOURCE" ;;
  }

  dimension: first_demo_date {
    type: date
    sql: ${TABLE}."FIRST_DEMO_DATE" ;;
  }

  dimension: partner_ref_code {
    type: string
    sql: ${TABLE}."PARTNER_REF_CODE" ;;
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension_group: opportunity_created_date {
    type: time
    sql: ${TABLE}."OPPORTUNITY_CREATED_DATE" ;;
  }

  dimension: opportunity_owner_id {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_ID" ;;
  }

  dimension: opportunity_sdr_owner {
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER" ;;
  }

  dimension: opportunity_name {
    type: string
    sql: ${TABLE}."OPPORTUNITY_NAME" ;;
  }

  dimension: stage_name {
    type: string
    sql: ${TABLE}."STAGE_NAME" ;;
  }

  dimension: probability {
    type: number
    sql: ${TABLE}."PROBABILITY" ;;
  }

  dimension: is_sales_qualified {
    type: string
    sql: ${TABLE}."IS_SALES_QUALIFIED" ;;
  }

  dimension: is_closed {
    type: string
    sql: ${TABLE}."IS_CLOSED" ;;
  }

  dimension: close_date {
    type: date
    sql: ${TABLE}."CLOSE_DATE" ;;
  }

  dimension: is_won {
    type: string
    sql: ${TABLE}."IS_WON" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: fiscal {
    type: string
    sql: ${TABLE}."FISCAL" ;;
  }

  dimension: loss_reason {
    type: string
    sql: ${TABLE}."LOSS_REASON" ;;
  }

  dimension: offered_platform {
    type: string
    sql: ${TABLE}."OFFERED_PLATFORM" ;;
  }

  dimension: closed_won_competitor_list {
    type: string
    sql: ${TABLE}."CLOSED_WON_COMPETITOR_LIST" ;;
  }

  dimension: closed_lost_competitor_list {
    type: string
    sql: ${TABLE}."CLOSED_LOST_COMPETITOR_LIST" ;;
  }

  dimension: eor_pricing {
    type: number
    sql: ${TABLE}."EOR_PRICING" ;;
  }

  dimension: eor_partner {
    type: string
    sql: ${TABLE}."EOR_PARTNER" ;;
  }

  dimension: expected_ftes {
    type: number
    sql: ${TABLE}."EXPECTED_FTES" ;;
  }

  dimension: contractor_pricing {
    type: number
    sql: ${TABLE}."CONTRACTOR_PRICING" ;;
  }

  dimension: expected_contractors {
    type: number
    sql: ${TABLE}."EXPECTED_CONTRACTORS" ;;
  }

  dimension: expected_shield {
    type: number
    sql: ${TABLE}."EXPECTED_SHIELD" ;;
  }

  dimension: ready_for_onboarding {
    type: string
    sql: ${TABLE}."READY_FOR_ONBOARDING" ;;
  }

  dimension: onboarding_start_date {
    type: date
    sql: ${TABLE}."ONBOARDING_START_DATE" ;;
  }

  dimension: onboarding_completed_date {
    type: date
    sql: ${TABLE}."ONBOARDING_COMPLETED_DATE" ;;
  }

  dimension: client_first_payment_date {
    type: date
    sql: ${TABLE}."CLIENT_FIRST_PAYMENT_DATE" ;;
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: deel_organization_id {
    type: string
    sql: ${TABLE}."DEEL_ORGANIZATION_ID" ;;
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
  }

  dimension_group: account_created_date {
    type: time
    sql: ${TABLE}."ACCOUNT_CREATED_DATE" ;;
  }

  dimension: account_owner_id {
    type: string
    sql: ${TABLE}."ACCOUNT_OWNER_ID" ;;
  }

  dimension: account_sdr_owner {
    type: string
    sql: ${TABLE}."ACCOUNT_SDR_OWNER" ;;
  }

  dimension: csm_id {
    type: string
    sql: ${TABLE}."CSM_ID" ;;
  }

  dimension: cs_customer_tier {
    type: string
    sql: ${TABLE}."CS_CUSTOMER_TIER" ;;
  }

  dimension: experience_owner {
    type: string
    sql: ${TABLE}."EXPERIENCE_OWNER" ;;
  }

  dimension: account_type {
    type: string
    sql: ${TABLE}."ACCOUNT_TYPE" ;;
  }

  dimension: source {
    type: string
    sql: ${TABLE}."SOURCE" ;;
  }

  dimension: company_size_segment {
    type: string
    sql: ${TABLE}."COMPANY_SIZE_SEGMENT" ;;
  }

  dimension: company_segment {
    type: string
    sql: ${TABLE}."COMPANY_SEGMENT" ;;
  }

  dimension: billing_country_code {
    type: string
    sql: ${TABLE}."BILLING_COUNTRY_CODE" ;;
  }

  dimension: account_industry {
    type: string
    sql: ${TABLE}."ACCOUNT_INDUSTRY" ;;
  }

  dimension: specialities {
    type: string
    sql: ${TABLE}."SPECIALITIES" ;;
  }

  set: detail {
    fields: [
      lead_id,
      lead_created_date_time,
      lead_owner_id,
      lead_sdr_owner,
      lead_email,
      lead_name,
      lead_industry,
      job_title,
      lead_country_code,
      no_of_contractors,
      status,
      unqualified_reason,
      no_show_date,
      is_converted,
      converted_date,
      demo_form_submitted,
      demo_booked,
      demo_completed,
      demo_converted,
      demo_closed,
      lead_source,
      opp_lead_source,
      first_demo_date,
      partner_ref_code,
      opportunity_id,
      opportunity_created_date_time,
      opportunity_owner_id,
      opportunity_sdr_owner,
      opportunity_name,
      stage_name,
      probability,
      is_sales_qualified,
      is_closed,
      close_date,
      is_won,
      type,
      fiscal,
      loss_reason,
      offered_platform,
      closed_won_competitor_list,
      closed_lost_competitor_list,
      eor_pricing,
      eor_partner,
      expected_ftes,
      contractor_pricing,
      expected_contractors,
      expected_shield,
      ready_for_onboarding,
      onboarding_start_date,
      onboarding_completed_date,
      client_first_payment_date,
      account_id,
      deel_organization_id,
      account_name,
      account_created_date_time,
      account_owner_id,
      account_sdr_owner,
      csm_id,
      cs_customer_tier,
      experience_owner,
      account_type,
      source,
      company_size_segment,
      company_segment,
      billing_country_code,
      account_industry,
      specialities
    ]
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

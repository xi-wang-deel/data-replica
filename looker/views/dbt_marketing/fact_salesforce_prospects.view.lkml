view: fact_salesforce_prospects {
  view_label: "Prospects"
  sql_table_name: "DBT_MARKETING"."FACT_SALESFORCE_PROSPECTS"
    ;;

  dimension: company {
    group_label: "Company Details"
    type: string
    sql: ${TABLE}."COMPANY" ;;
  }

  dimension: company_size {
    group_label: "Company Details"
    type: string
    sql: ${TABLE}."COMPANY_SIZE" ;;
  }

  dimension: contact_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."CONTACT_ID" ;;
  }

  dimension: account_id {
    group_label: "IDs"
    description: "Based on the opportunity connected to each prospect if one exists, null otherwise"
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: country_name {
    type: string
    sql: ${TABLE}."COUNTRY_NAME" ;;
  }

  # dimension: email {
  #   group_label: "Prospect Details"
  #   type: string
  #   sql: ${TABLE}."EMAIL" ;;
  # }

  dimension_group: first_demo {
    view_label: "Milestones"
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
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_DEMO_AT" ;;
  }

  dimension: hubspot_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}."HUBSPOT_ID" ;;
  }

  dimension: inbound_product_interest {
    type: string
    sql: ${TABLE}."INBOUND_PRODUCT_INTEREST" ;;
  }

  dimension: industry {
    group_label: "Company Details"
    type: string
    sql: ${TABLE}."INDUSTRY" ;;
  }

  dimension: is_no_show {
    group_label: "Status"
    type: yesno
    sql: ${TABLE}."IS_NO_SHOW" ;;
  }

  dimension: lead_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."LEAD_ID" ;;
  }

  dimension: lead_source {
    group_label: "Lead Source"
    type: string
    sql: ${TABLE}."LEAD_SOURCE" ;;
  }

  dimension: lead_source_details {
    group_label: "Lead Source"
    type: string
    sql: ${TABLE}."LEAD_SOURCE_DETAILS" ;;
  }

  dimension: lead_source_type {
    group_label: "Lead Source"
    type: string
    sql: ${TABLE}."LEAD_SOURCE_TYPE" ;;
  }

  # dimension: name {
  #   group_label: "Prospect Details"
  #   type: string
  #   sql: ${TABLE}."NAME" ;;
  # }

  dimension: owner_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OWNER_ID" ;;
  }

  dimension: partner_lead_source {
    group_label: "Lead Source"
    type: string
    sql: ${TABLE}."PARTNER_LEAD_SOURCE" ;;
  }

  # dimension: phone {
  #   group_label: "Prospect Details"
  #   type: string
  #   sql: ${TABLE}."PHONE" ;;
  # }

  dimension: prospect_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."PROSPECT_ID" ;;
  }

  dimension: status {
    group_label: "Status"
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: status_details {
    group_label: "Status"
    type: string
    sql: ${TABLE}."STATUS_DETAILS" ;;
  }

  dimension: sub_status {
    group_label: "Status"
    type: string
    sql: ${TABLE}."SUB_STATUS" ;;
  }

  dimension: title {
    group_label: "Prospect Details"
    type: string
    sql: ${TABLE}."TITLE" ;;
  }

  dimension: website {
    group_label: "Company Details"
    type: string
    sql: ${TABLE}."WEBSITE" ;;
  }

  dimension: opportunity_type {
    group_label: "Opportunity Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_TYPE" ;;
  }

  dimension: is_won {
    group_label: "Opportunity Details"
    type: string
    sql: ${TABLE}."IS_WON" ;;
  }

  dimension: lost_reason {
    group_label: "Opportunity Details"
    type: string
    sql: ${TABLE}."LOST_REASON" ;;
  }

  dimension: lost_sub_reason {
    group_label: "Opportunity Details"
    type: string
    sql: ${TABLE}."LOST_SUB_REASON" ;;
  }

  dimension: opportunity_owner_id {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_ID" ;;
  }

  dimension: opportunity_owner_name {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_NAME" ;;
  }

  dimension: opportunity_owner_title {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_TITLE" ;;
  }

  dimension: opportunity_owner_country {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_COUNTRY" ;;
  }

  dimension: opportunity_owner_segment {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SEGMENT" ;;
  }

  dimension: opportunity_owner_team {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_TEAM" ;;
  }

  dimension: opportunity_owner_sales_lead {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SALES_LEAD" ;;
  }

  dimension: opportunity_sdr_owner_id {
    group_label: "SDR Owner Details"
    label: "SDR Owner ID"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_ID" ;;
  }

  dimension: opportunity_sdr_owner_name {
    group_label: "SDR Owner Details"
    label: "SDR Owner Name"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_NAME" ;;
  }

  dimension: opportunity_sdr_owner_title {
    group_label: "SDR Owner Details"
    label: "SDR Owner Title"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_TITLE" ;;
  }

  dimension: opportunity_sdr_owner_country {
    group_label: "SDR Owner Details"
    label: "SDR Owner Country"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_COUNTRY" ;;
  }

  dimension: opportunity_sdr_owner_segment {
    group_label: "SDR Owner Details"
    label: "SDR Owner Country"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_SEGMENT" ;;
  }

  dimension: opportunity_sdr_owner_team {
    group_label: "SDR Owner Details"
    label: "SDR Owner Team"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_TEAM" ;;
  }

  dimension: opportunity_sdr_owner_sales_lead {
    group_label: "SDR Owner Details"
    label: "SDR Owner Sales Lead"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_SALES_LEAD" ;;
  }


  ################
  #--TIMESTAMPS--#
  ################

  dimension_group: prospect_created {
    view_label: "Milestones"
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
    sql: ${TABLE}."PROSPECT_CREATED_AT" ;;
  }

  dimension_group: lead_created {
    view_label: "Milestones"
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
    sql: CAST(${TABLE}."LEAD_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: contact_created {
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
    sql: CAST(${TABLE}."CONTACT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: marketing_engaged {
    view_label: "Milestones"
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
    convert_tz: no
    datatype: date
    sql: ${TABLE}."MARKETING_ENGAGED_AT" ;;
  }

  dimension_group: marketing_qualified {
    view_label: "Milestones"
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
    sql: CAST(${TABLE}."MARKETING_QUALIFIED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: sales_working {
    view_label: "Milestones"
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
    sql: CAST(${TABLE}."SALES_WORKING_AT" AS TIMESTAMP_NTZ) ;;
  }


  dimension_group: nurtured {
    view_label: "Milestones"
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
    sql: CAST(${TABLE}."NURTURED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: opportunity_created {
    view_label: "Milestones"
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
    sql: CAST(${TABLE}."OPPORTUNITY_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: sales_qualified {
    view_label: "Milestones"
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
    sql: CAST(${TABLE}."SALES_QUALIFIED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: closed_won {
    view_label: "Milestones"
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
    sql: CAST(${TABLE}."CLOSED_WON_AT" AS TIMESTAMP_NTZ) ;;
  }


  ################
  #---MEASURES---#
  ################

  measure: num_prospects {
    type: count
    drill_fields: [drill_set*]
  }

  measure: num_marketing_engaged {
    type: count
    filters: [
      marketing_engaged_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_marketing_qualified {
    type: count
    filters: [
      marketing_qualified_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_sales_working {
    type: count
    filters: [
      sales_working_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_demo_booked {
    type: count
    filters: [
      first_demo_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_demo_completed {
    type: count
    filters: [
      first_demo_date: "before today",
      is_no_show: "No"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_nurtured {
    type: count
    filters: [
      nurtured_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_completed_demos {
    group_label: "Demos"
    type: sum
    sql: ${TABLE}."NUM_COMPLETED_DEMOS" ;;
  }

  measure: num_scheduled_demos {
    group_label: "Demos"
    type: sum
    sql: ${TABLE}."NUM_SCHEDULED_DEMOS" ;;
  }

  measure: num_converted_to_opp {
    type: count
    filters: [
      opportunity_created_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_sales_qualified {
    type: count
    filters: [
      sales_qualified_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_closed_won {
    type: count
    filters: [
      closed_won_date: "-NULL"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_expected_ic {
    group_label: "Opportunity Expected Values"
    type: sum
    sql: ${TABLE}."NUM_EXPECTED_IC" ;;
  }

  measure: num_expected_EOR {
    group_label: "Opportunity Expected Values"
    type: sum
    sql: ${TABLE}."NUM_EXPECTED_EOR" ;;
  }

    # Ratios

  measure: created_to_mql {
    label: "% Created to MQL"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_marketing_qualified} / nullif(${num_prospects}, 0) ;;
    value_format_name: percent_1
    drill_fields: [drill_set*]
  }

  measure: mql_to_sales_working {
    label: "% MQL to Sales Working"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_sales_working} / nullif(${num_marketing_qualified}, 0) ;;
    value_format_name: percent_1
    drill_fields: [drill_set*]
  }

  measure: sales_working_to_demo_completed {
    label: "% Sales Working to Demo Completed"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_demo_completed} / nullif(${num_sales_working}, 0) ;;
    value_format_name: percent_1
    drill_fields: [drill_set*]
  }

  measure: created_to_demo_completed {
    label: "% Created to Demo Completed"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_demo_completed} / nullif(${num_prospects}, 0) ;;
    value_format_name: percent_1
    drill_fields: [drill_set*]
  }

  measure: demo_completed_to_sqo {
    label: "% Demo Completed to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_sales_qualified} / nullif(${num_demo_completed}, 0) ;;
    value_format_name: percent_1
    drill_fields: [drill_set*]
  }

  measure: sqo_to_closed_won {
    label: "% Demo Completed to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_closed_won} / nullif(${num_sales_qualified}, 0) ;;
    value_format_name: percent_1
    drill_fields: [drill_set*]
    }

  set: drill_set {
    fields: [
      lead_id,
      contact_id,
      hubspot_id,
      company,
      prospect_created_time,
      marketing_engaged_time,
      marketing_engaged_time,
      sales_working_time,
      first_demo_time

    ]
  }

}

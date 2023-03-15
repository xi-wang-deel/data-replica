view: fact_salesforce_opportunities {
  sql_table_name: "DBT_MARKETING"."FACT_SALESFORCE_OPPORTUNITIES"
    ;;

  dimension: account_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: is_won {
    type: yesno
    sql: ${TABLE}."IS_WON" ;;
  }

  dimension_group: opportunity_close {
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
    sql: ${TABLE}."OPPORTUNITY_CLOSE_DATE" ;;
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
    sql: ${TABLE}."OPPORTUNITY_CREATED_AT" ;;
  }

  dimension: organization_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: opportunity_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension: opportunity_name {
    type: string
    sql: ${TABLE}."OPPORTUNITY_NAME" ;;
  }

  dimension: opportunity_type {
    type: string
    sql: ${TABLE}."OPPORTUNITY_TYPE" ;;
  }

  dimension: opportunity_lead_source {
    type: string
    sql: ${TABLE}."OPPORTUNITY_LEAD_SOURCE" ;;
  }

  dimension: lost_reason {
    type: string
    sql: ${TABLE}."LOST_REASON" ;;
  }

  dimension: lost_sub_reason {
    type: string
    sql: ${TABLE}."LOST_SUB_REASON" ;;
  }

  dimension: num_expected_ic {
    group_label: "Opportunity Expected Values"
    label: "Total # Expected IC"
    description: "The total number of expected ICs, given for each opportunity at creation time"
    type: number
    sql: ${TABLE}."NUM_EXPECTED_IC" ;;
  }

  dimension: num_expected_EOR {
    group_label: "Opportunity Expected Values"
    label: "Total # Expected EOR"
    description: "The total number of expected EORs, given for each opportunity at creation time"
    type: number
    sql: ${TABLE}."NUM_EXPECTED_EOR" ;;
  }

  dimension: opportunity_sdr_owner_manager {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_MANAGER" ;;
  }

  dimension: opportunity_owner_country {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_COUNTRY" ;;
  }

  dimension: opportunity_owner_id {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_ID" ;;
  }

  dimension: opportunity_owner_manager {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_MANAGER" ;;
  }

  dimension: opportunity_owner_name {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_NAME" ;;
  }

  dimension: opportunity_owner_region {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_REGION" ;;
  }

  dimension: opportunity_owner_sales_lead {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SALES_LEAD" ;;
  }

  dimension: opportunity_owner_segment {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SEGMENT" ;;
  }

  dimension: opportunity_owner_sub_region {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SUB_REGION" ;;
  }

  dimension: opportunity_owner_team {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_TEAM" ;;
  }

  dimension: opportunity_owner_title {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_TITLE" ;;
  }

  dimension: opportunity_sdr_owner_country {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_COUNTRY" ;;
  }

  dimension: opportunity_sdr_owner_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_ID" ;;
  }

  dimension: opportunity_sdr_owner_name {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_NAME" ;;
  }

  dimension: opportunity_sdr_owner_region {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_REGION" ;;
  }

  dimension: opportunity_sdr_owner_sales_lead {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_SALES_LEAD" ;;
  }

  dimension: opportunity_sdr_owner_segment {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_SEGMENT" ;;
  }

  dimension: opportunity_sdr_owner_sub_region {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_SUB_REGION" ;;
  }

  dimension: opportunity_sdr_owner_team {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_TEAM" ;;
  }

  dimension: opportunity_sdr_owner_title {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_TITLE" ;;
  }

  dimension: stage_name {
    type: string
    sql: ${TABLE}."STAGE_NAME" ;;
  }

  ################
  #---MEASURES---#
  ################

  measure: num_opportunities {
    type: count
    drill_fields: [drill_set*]
  }

  measure: num_closed_opportunities {
    type: count
    drill_fields: [drill_set*]
    filters: {
      field: opportunity_close_date
      value: "-NULL"
    }
  }

  measure: num_closed_won_opportunities {
    type: count
    drill_fields: [drill_set*]
    filters: [opportunity_close_date: "-NULL",
              is_won: "Yes"]
  }


  set: drill_set {
    fields: [opportunity_owner_name, stage_name, opportunity_sdr_owner_name]
  }
}

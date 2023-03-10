view: fact_salesforce_opportunities {
  sql_table_name: "DBT_MARKETING"."FACT_SALESFORCE_OPPORTUNITIES"
    ;;

  dimension: account_id {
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

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension: opportunity_manager {
    type: string
    sql: ${TABLE}."OPPORTUNITY_MANAGER" ;;
  }

  dimension: opportunity_owner_country {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_COUNTRY" ;;
  }

  dimension: opportunity_owner_id {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_ID" ;;
  }

  dimension: opportunity_owner_manager {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_MANAGER" ;;
  }

  dimension: opportunity_owner_name {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_NAME" ;;
  }

  dimension: opportunity_owner_region {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_REGION" ;;
  }

  dimension: opportunity_owner_sales_lead {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SALES_LEAD" ;;
  }

  dimension: opportunity_owner_segment {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SEGMENT" ;;
  }

  dimension: opportunity_owner_sub_region {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SUB_REGION" ;;
  }

  dimension: opportunity_owner_team {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_TEAM" ;;
  }

  dimension: opportunity_owner_title {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_TITLE" ;;
  }

  dimension: opportunity_sdr_owner_country {
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_COUNTRY" ;;
  }

  dimension: opportunity_sdr_owner_id {
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_ID" ;;
  }

  dimension: opportunity_sdr_owner_name {
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_NAME" ;;
  }

  dimension: opportunity_sdr_owner_region {
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_REGION" ;;
  }

  dimension: opportunity_sdr_owner_sales_lead {
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_SALES_LEAD" ;;
  }

  dimension: opportunity_sdr_owner_segment {
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_SEGMENT" ;;
  }

  dimension: opportunity_sdr_owner_sub_region {
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_SUB_REGION" ;;
  }

  dimension: opportunity_sdr_owner_team {
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_TEAM" ;;
  }

  dimension: opportunity_sdr_owner_title {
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

view: resource_downloads {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing.resource_downloads_attribution
    -- if prod -- analytics.dbt_marketing.resource_downloads_attribution
    ;;

  dimension: conversion_id {
    type: string
    hidden: yes
    sql: ${TABLE}."CONVERSION_ID" ;;
  }

  dimension: contact_id {
    type: number
    hidden: yes
    sql: ${TABLE}."CONTACT_ID" ;;
  }

  dimension: contact_email {
    type: string
    sql: ${TABLE}."CONTACT_EMAIL" ;;
  }

  dimension: contact_phone {
    type: string
    hidden: yes
    sql: ${TABLE}."CONTACT_PHONE" ;;
  }

  dimension: hubspot_lastest_source {
    type: string
    hidden: yes
    sql: ${TABLE}."HUBSPOT_LASTEST_SOURCE" ;;
  }

  dimension: contact_headquarters {
    type: string
    sql: ${TABLE}."CONTACT_HEADQUARTERS" ;;
  }

  dimension: contact_details {
    type: string
    sql: ${TABLE}."CONTACT_DETAILS" ;;
  }

  dimension: contact_company {
    type: string
    sql: ${TABLE}."CONTACT_COMPANY" ;;
  }

  dimension_group: submitted {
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
    sql: CAST(${TABLE}."SUBMITTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: title {
    type: string
    sql: ${TABLE}."TITLE" ;;
  }

  dimension: form_id {
    type: string
    sql: ${TABLE}."FORM_ID" ;;
  }

  dimension: portal_id {
    type: number
    sql: ${TABLE}."PORTAL_ID" ;;
  }

  dimension: page_url {
    type: string
    sql: ${TABLE}."PAGE_URL" ;;
  }

  dimension: gated_asset {
    type: string
    sql: ${TABLE}."GATED_ASSET" ;;
  }

  dimension: language_variant {
    type: string
    sql: ${TABLE}."LANGUAGE_VARIANT" ;;
  }

  dimension: is_heap_joined {
    type: number
    sql: ${TABLE}."IS_HEAP_JOINED" ;;
  }

  dimension: channel_group {
    type: string
    sql: ${TABLE}."CHANNEL_GROUP" ;;
  }

  dimension: channel {
    type: string
    sql: ${TABLE}."CHANNEL" ;;
  }

  dimension: campaign {
    type: string
    sql: ${TABLE}."CAMPAIGN" ;;
  }

  dimension: ad {
    type: string
    sql: ${TABLE}."AD" ;;
  }

  dimension: keyword {
    type: string
    sql: ${TABLE}."KEYWORD" ;;
  }

  dimension: country_heap {
    type: string
    sql: ${TABLE}."COUNTRY_HEAP" ;;
  }

  measure: resources_downloaded {
    type: sum
    sql: ${TABLE}."RESOURCE_DOWNLOADED" ;;
  }

  measure: resources_downloaded_MTD {
    type: sum
    sql:
    CASE WHEN
    date_part('day', current_timestamp) >= date_part('day', ${submitted_raw})
    THEN ${TABLE}."RESOURCE_DOWNLOADED" ELSE NULL END ;;
  }

}

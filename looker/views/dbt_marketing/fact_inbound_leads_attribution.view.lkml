view: inbound_leads {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing.fact_inbound_leads_attribution
    -- if prod -- analytics.dbt_marketing.fact_inbound_leads_attribution
    ;;

  dimension: id {
    type: string
    sql: ${TABLE}."ID" ;;
  }

  dimension: lead_or_contact {
    type: string
    sql: ${TABLE}."LEAD_OR_CONTACT" ;;
  }

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
  }

  dimension: industry {
    type: string
    sql: ${TABLE}."INDUSTRY" ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }

  dimension: country_name {
    type: string
    sql: ${TABLE}."COUNTRY_NAME" ;;
  }

  dimension: tier {
    type: string
    sql: ${TABLE}."TIER" ;;
  }

  dimension: account_region {
    type: string
    sql: ${TABLE}."ACCOUNT_REGION" ;;
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}."COMPANY_NAME" ;;
  }

  dimension: company_website {
    type: string
    sql: ${TABLE}."COMPANY_WEBSITE" ;;
  }

  dimension: company_size {
    type: string
    sql: ${TABLE}."COMPANY_SIZE" ;;
  }

  dimension: phone_number {
    type: string
    sql: ${TABLE}."PHONE_NUMBER" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: lead_source {
    type: string
    sql: ${TABLE}."LEAD_SOURCE" ;;
  }

  dimension: lead_source_details {
    type: string
    sql: ${TABLE}."LEAD_SOURCE_DETAILS" ;;
  }

  dimension: owner_id {
    type: string
    sql: ${TABLE}."OWNER_ID" ;;
  }

  dimension: partner_ref_code {
    type: string
    sql: ${TABLE}."PARTNER_REF_CODE" ;;
  }

  dimension: inbound_product_interest {
    type: string
    sql: ${TABLE}."INBOUND_PRODUCT_INTEREST" ;;
  }

  dimension: sfdc_utm_campaign {
    type: string
    sql: ${TABLE}."SFDC_UTM_CAMPAIGN" ;;
  }

  dimension_group: created_date {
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
    sql: CAST(${TABLE}."CREATED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: lead_created_date {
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

  dimension_group: contact_created_date {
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
    sql: CAST(${TABLE}."CONTACT_CREATED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: created_date_contact_preferred {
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
    sql: CAST(coalesce(${TABLE}."CONTACT_CREATED_DATE", ${TABLE}."LEAD_CREATED_DATE") AS TIMESTAMP_NTZ) ;;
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

  dimension: of_scheduled_demos {
    type: number
    sql: ${TABLE}."OF_SCHEDULED_DEMOS" ;;
  }

  dimension: of_completed_demos {
    type: number
    sql: ${TABLE}."OF_COMPLETED_DEMOS" ;;
  }

  dimension: is_no_show {
    type: yesno
    sql: ${TABLE}."IS_NO_SHOW" ;;
  }

  dimension: is_converted {
    type: yesno
    sql: ${TABLE}."IS_CONVERTED" ;;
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
    sql: ${TABLE}."OPP_CREATED_DATE" ;;
  }

  dimension_group: sales_qualified {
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
    sql: ${TABLE}."SALES_QUALIFIED_DATE" ;;
  }

  dimension: unqualified_reason_other {
    type: string
    sql: ${TABLE}."UNQUALIFIED_REASON_OTHER" ;;
  }

  dimension: unqualified_reason {
    type: string
    sql: ${TABLE}."UNQUALIFIED_REASON" ;;
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension: opp_stage_name {
    type: string
    sql: ${TABLE}."OPP_STAGE_NAME" ;;
  }

  dimension: opp_type {
    type: string
    sql: ${TABLE}."OPP_TYPE" ;;
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: has_hr_demo {
      type: yesno
      sql: ${TABLE}."HAS_HR_DEMO" ;;
    }

  dimension: is_heap_joined {
    type: number
    sql: ${TABLE}."IS_HEAP_JOINED" ;;
  }

  dimension: device {
    type: string
    sql: ${TABLE}."DEVICE" ;;
  }

  dimension: heap_country {
    type: string
    sql: ${TABLE}."COUNTRY" ;;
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

  dimension: campaign_region {
    type: string
    sql: ${TABLE}."CAMPAIGN_REGION" ;;
  }

  dimension: campaign_type {
    type: string
    sql: ${TABLE}."CAMPAIGN_TYPE" ;;
  }

  dimension: campaign_group {
    type: string
    sql: ${TABLE}."CAMPAIGN_GROUP" ;;
  }

  dimension: ad_type {
    type: string
    sql: ${TABLE}."AD_TYPE" ;;
  }

  dimension: ad {
    type: string
    sql: ${TABLE}."AD" ;;
  }

  dimension: keyword {
    type: string
    sql: ${TABLE}."KEYWORD" ;;
  }

  dimension: place {
    type: string
    sql: ${TABLE}."PLACE" ;;
  }

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${created_date_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${created_date_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${created_date_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${created_date_quarter})
    END ;;
  }

    ################
    #---MEASURES---#
    ################

  measure: object_created  {
    type: sum
    sql: ${TABLE}."OBJECT_CREATED" ;;
    drill_fields: []
  }

  measure: object_created_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', CAST(${TABLE}."CREATED_DATE" AS TIMESTAMP_NTZ))
    THEN ${TABLE}."OBJECT_CREATED" ELSE NULL END ;;
    drill_fields: []
  }

  measure: demo_booked  {
    type: sum
    sql: ${TABLE}."DEMO_BOOKED" ;;
    drill_fields: []
  }

  measure: demo_booked_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', CAST(${TABLE}."CREATED_DATE" AS TIMESTAMP_NTZ))
    THEN ${TABLE}."DEMO_BOOKED" ELSE NULL END ;;
    drill_fields: []
  }

  measure: demo_completed  {
    type: sum
    sql: ${TABLE}."DEMO_COMPLETED" ;;
    drill_fields: []
  }

  measure: demo_completed_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', CAST(${TABLE}."CREATED_DATE" AS TIMESTAMP_NTZ))
    THEN ${TABLE}."DEMO_COMPLETED" ELSE NULL END ;;
    drill_fields: []
  }

  measure: converted_to_contact  {
    type: sum
    sql: ${TABLE}."CONVERTED_TO_CONTACT" ;;
    drill_fields: []
  }

  measure: converted_to_contact_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', CAST(${TABLE}."CREATED_DATE" AS TIMESTAMP_NTZ))
    THEN ${TABLE}."CONVERTED_TO_CONTACT" ELSE NULL END ;;
    drill_fields: []
  }

  measure: converted_to_opp  {
    type: sum
    sql: ${TABLE}."CONVERTED_TO_OPP" ;;
    drill_fields: []
  }

  measure: converted_to_opp_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', CAST(${TABLE}."CREATED_DATE" AS TIMESTAMP_NTZ))
    THEN ${TABLE}."CONVERTED_TO_OPP" ELSE NULL END ;;
    drill_fields: []
  }

  measure: opp_closed_won  {
    type: sum
    sql: ${TABLE}."OPP_CLOSED_WON" ;;
    drill_fields: []
  }

  measure: opp_closed_won_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', CAST(${TABLE}."CREATED_DATE" AS TIMESTAMP_NTZ))
    THEN ${TABLE}."OPP_CLOSED_WON" ELSE NULL END ;;
    drill_fields: []
  }

  measure: revenue  {
    type: sum
    sql: ${TABLE}."REVENUE" ;;
    drill_fields: []
  }

  measure: ratio_object_created_to_demo_booked {
    type: number
    value_format_name: percent_2
    sql: ${demo_booked}/NULLIF(${object_created},0) ;;
  }

  measure: ratio_object_created_to_converted_to_opp {
    type: number
    value_format_name: percent_2
    sql: ${converted_to_opp}/NULLIF(${object_created},0) ;;
  }

  measure: ratio_demo_booked_to_converted_to_opp {
    type: number
    value_format_name: percent_2
    sql: ${converted_to_opp}/NULLIF(${demo_booked},0) ;;
  }

  measure: ratio_converted_to_opp_to_opp_closed_won {
    type: number
    value_format_name: percent_2
    sql: ${opp_closed_won}/NULLIF(${converted_to_opp},0) ;;
  }

  measure: ratio_demo_booked_to_opp_closed_won {
    type: number
    value_format_name: percent_2
    sql: ${opp_closed_won}/NULLIF(${demo_booked},0) ;;
  }
}

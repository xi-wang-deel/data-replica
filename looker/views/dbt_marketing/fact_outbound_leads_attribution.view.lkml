view: outbound_leads {
  sql_table_name: "DBT_MARKETING"."FACT_OUTBOUND_LEADS_ATTRIBUTION"
    ;;


  dimension: keyword {
    type: string
    sql: ${TABLE}."KEYWORD" ;;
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
    sql: ${TABLE}."NO_OF_CONTRACTORS" ;;
  }

  dimension: phone_number {
    type: string
    sql: ${TABLE}."LEAD_PHONE_NUMBER" ;;
  }

  dimension: phone_number_int {
    type: number
    sql: ${TABLE}."LEAD_PHONE_NUMBER_INT" ;;
  }

  dimension: place {
    type: string
    sql: ${TABLE}."PLACE" ;;
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: ad {
    type: string
    sql: ${TABLE}."AD" ;;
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

  dimension: channel {
    type: string
    sql: ${TABLE}."CHANNEL" ;;
  }

  dimension: h_demo_booked {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEMO_BOOKED" ;;
  }

  dimension: h_demo_closed {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEMO_CLOSED" ;;
  }

  dimension: h_demo_completed {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEMO_COMPLETED" ;;
  }

  dimension: h_demo_converted {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEMO_CONVERTED" ;;
  }

  dimension: h_demo_form_submitted {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEMO_FORM_SUBMITTED" ;;
  }

  dimension: is_heap_joined {
    type: number
    sql: ${TABLE}."IS_HEAP_JOINED" ;;
  }

  dimension: device {
    type: string
    sql: ${TABLE}."DEVICE" ;;
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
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

  dimension: country {
    type: string
    sql: ${TABLE}."LEAD_COUNTRY_CODE" ;;
  }

  dimension: email {
    type: string
    sql: ${TABLE}."LEAD_EMAIL" ;;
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

  dimension: is_converted {
    type: yesno
    sql: ${TABLE}."IS_CONVERTED" ;;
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
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${lead_created_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${lead_created_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${lead_created_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${lead_created_quarter}
    END ;;
  }

  dimension: lead_source {
    type: string
    sql: ${TABLE}."LEAD_SOURCE" ;;
  }

  dimension: lead_source_details {
    type: string
    sql: ${TABLE}."LEAD_SOURCE_DETAILS" ;;
  }

  dimension: lead_owner {
    type: string
    sql: ${TABLE}."LEAD_OWNER" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."LEAD_NAME" ;;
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

  dimension: no_of_contractors {
    type: string
    sql: ${TABLE}."NO_OF_CONTRACTORS" ;;
  }

  dimension_group: no_show_date {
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

  # dimension: opp_stage_name {
  #   type: string
  #   sql: ${TABLE}."OPP_STAGE_NAME" ;;
  # }

  dimension: partner_ref_code {
    type: string
    sql: ${TABLE}."PARTNER_REF_CODE" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: unqualified_reason {
    type: string
    sql: ${TABLE}."UNQUALIFIED_REASON" ;;
  }

  measure: demos_booked  {
    type: sum
    sql: ${h_demo_booked} ;;
    drill_fields: []
  }

  measure: demos_closed  {
    type: sum
    sql: ${h_demo_closed} ;;
    drill_fields: []
  }

  measure: demos_completed  {
    type: sum
    sql: ${h_demo_completed} ;;
    drill_fields: []
  }

  measure: demos_converted  {
    type: sum
    sql: ${h_demo_converted} ;;
    drill_fields: []
  }

  measure: demo_forms_submitted  {
    type: sum
    sql: ${h_demo_form_submitted} ;;
    drill_fields: []
  }

  measure: demos_booked_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${lead_created_raw})
    THEN ${h_demo_booked} ELSE NULL END ;;
    drill_fields: []
  }

  measure: demos_closed_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${lead_created_raw})
    THEN ${h_demo_closed} ELSE NULL END ;;
    drill_fields: []
  }

  measure: demos_completed_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${lead_created_raw})
    THEN ${h_demo_completed} ELSE NULL END ;;
    drill_fields: []
  }

  measure: demos_converted_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${lead_created_raw})
    THEN ${h_demo_converted} ELSE NULL END ;;
    drill_fields: []
  }

  measure: demo_forms_submitted_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${lead_created_raw})
    THEN ${h_demo_form_submitted} ELSE NULL END ;;
    drill_fields: []
  }

  measure: ratio_form_to_demo_booked {
    type: number
    value_format_name: percent_2
    sql: ${demos_booked}/NULLIF(${demo_forms_submitted},0) ;;
  }

  measure: ratio_demo_booked_to_converted {
    type: number
    value_format_name: percent_2
    sql: ${demos_converted}/NULLIF(${demos_booked},0) ;;
  }

  measure: ratio_demo_converted_to_closed {
    type: number
    value_format_name: percent_2
    sql: ${demos_closed}/NULLIF(${demos_converted},0) ;;
  }

  measure: ratio_demo_booked_to_closed {
    type: number
    value_format_name: percent_2
    sql: ${demos_closed}/NULLIF(${demos_booked},0) ;;
  }

  # ## testing

  # measure: demos_booked_MTD_last_month  {
  #   type: sum
  #   sql:
  #   lag((CASE WHEN date_part('day', CURRENT_TIMESTAMP)-1 >= date_part('day', ${lead_created_raw}) THEN ${h_demo_booked} ELSE NULL END),1)
  #   over (order by date_trunc('day',${lead_created_raw}));;
  #   drill_fields: []
  # }

  # measure: lead_mtd_change {
  #   type: number
  #   value_format_name: percent_2
  #   sql: (${demos_booked_MTD}-${demos_booked_MTD_last_month})/NULLIF(${demos_booked_MTD_last_month},0) ;;
  # }

}

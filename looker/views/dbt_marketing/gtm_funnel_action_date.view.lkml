view: gtm_funnel_action_date {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing.gtm_funnel_action_date
    -- if prod -- analytics.dbt_marketing.gtm_funnel_action_date
    ;;

  dimension_group: date {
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
    sql: CAST(${TABLE}."DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }

  dimension: campaign_region {
    type: string
    sql: ${TABLE}."CAMPAIGN_REGION" ;;
  }

  dimension: tier {
    type: string
    sql: ${TABLE}."TIER" ;;
  }

  dimension: sf_no_of_contractors {
    type: string
    sql: ${TABLE}."COMPANY_SIZE" ;;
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

  dimension: owner_id {
    type: string
    sql: ${TABLE}."OWNER_ID" ;;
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
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${date_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${date_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${date_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${date_quarter})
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
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${date_raw})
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
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${date_raw})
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
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${date_raw})
    THEN ${TABLE}."DEMO_COMPLETED" ELSE NULL END ;;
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
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${date_raw})
    THEN ${TABLE}."CONVERTED_TO_OPP" ELSE NULL END ;;
    drill_fields: []
  }

  measure: ratio_object_created_to_demo_booked {
    type: number
    value_format_name: percent_2
    sql: ${demo_booked}/NULLIF(${object_created},0) ;;
  }

  measure: ratio_demo_booked_to_converted_to_opp {
    type: number
    value_format_name: percent_2
    sql: ${converted_to_opp}/NULLIF(${demo_booked},0) ;;
  }
}

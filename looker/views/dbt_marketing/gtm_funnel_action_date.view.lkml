view: gtm_funnel_action_date {
  sql_table_name: "DBT_MARKETING"."GTM_FUNNEL_ACTION_DATE"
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

  dimension: country {
    type: string
    sql: ${TABLE}."LEAD_COUNTRY_CODE" ;;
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
    sql: ${TABLE}."NO_OF_CONTRACTORS" ;;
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

  dimension: lead_owner {
    type: string
    sql: ${TABLE}."LEAD_OWNER" ;;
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
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${date_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${date_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${date_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${date_quarter}
    END ;;
  }

  ################
  #---MEASURES---#
  ################

  measure: demo_form_submitted  {
    type: sum
    sql: ${TABLE}."DEMO_FORM_SUBMITTED" ;;
    drill_fields: []
  }

  measure: demo_form_submitted_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${date_raw})
    THEN ${TABLE}."DEMO_FORM_SUBMITTED" ELSE NULL END ;;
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

  measure: demo_converted  {
    type: sum
    sql: ${TABLE}."DEMO_CONVERTED" ;;
    drill_fields: []
  }

  measure: demo_converted_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${date_raw})
    THEN ${TABLE}."DEMO_CONVERTED" ELSE NULL END ;;
    drill_fields: []
  }

  measure: ratio_demo_form_submitted_to_booked {
    type: number
    value_format_name: percent_2
    sql: ${demo_booked}/NULLIF(${demo_form_submitted},0) ;;
  }

  measure: ratio_demo_booked_to_converted {
    type: number
    value_format_name: percent_2
    sql: ${demo_converted}/NULLIF(${demo_booked},0) ;;
  }
}

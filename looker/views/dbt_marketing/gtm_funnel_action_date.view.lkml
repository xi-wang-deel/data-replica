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

  dimension: h_demo_forms_submitted {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEMO_FORMS_SUBMITTED" ;;
  }

  dimension: h_demos_booked {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEMOS_BOOKED" ;;
  }

  dimension: h_demos_completed {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEMOS_COMPLETED" ;;
  }

  dimension: h_demos_converted {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEMOS_CONVERTED" ;;
  }

  ##################
  #---PARAMETERS---#
  ##################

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

  measure: demos_booked  {
    type: sum
    sql: ${h_demos_booked} ;;
    drill_fields: []
  }

  measure: demos_completed  {
    type: sum
    sql: ${h_demos_completed} ;;
    drill_fields: []
  }

  measure: demos_converted  {
    type: sum
    sql: ${h_demos_converted} ;;
    drill_fields: []
  }

  measure: demo_forms_submitted  {
    type: sum
    sql: ${h_demo_forms_submitted} ;;
    drill_fields: []
  }

  measure: demos_booked_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${date_raw})
    THEN ${h_demos_booked} ELSE NULL END ;;
    drill_fields: []
  }

  measure: demos_completed_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${date_raw})
    THEN ${h_demos_completed} ELSE NULL END ;;
    drill_fields: []
  }

  measure: demos_converted_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${date_raw})
    THEN ${h_demos_converted} ELSE NULL END ;;
    drill_fields: []
  }

  measure: demo_forms_submitted_MTD  {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${date_raw})
    THEN ${h_demo_forms_submitted} ELSE NULL END ;;
    drill_fields: []
  }

  measure: ratio_form_to_demo_booked {
    type: number
    value_format_name: percent_2
    sql: ${demos_booked}/NULLIF(${demo_forms_submitted},0) ;;
  }

  measure: ratio_demo_booked_to_sqo {
    type: number
    value_format_name: percent_2
    sql: ${demos_converted}/NULLIF(${demos_booked},0) ;;
  }
}

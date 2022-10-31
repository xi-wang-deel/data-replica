view: paid_performance_with_countries {
  sql_table_name: "DBT_MARKETING"."PAID_PERFORMANCE_WITH_COUNTRIES"
    ;;

  dimension_group: day {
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
    sql: ${TABLE}."DAY" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: company_size {
    type: string
    sql: ${TABLE}."COMPANY_SIZE" ;;
  }

  dimension: channel {
    type: string
    sql: ${TABLE}."CHANNEL" ;;
  }

  dimension: campaign {
    type: string
    sql: ${TABLE}."CAMPAIGN" ;;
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

  dimension: campaign_region {
    type: string
    sql: ${TABLE}."CAMPAIGN_REGION" ;;
  }

  dimension: tier {
    type: string
    sql: ${TABLE}."TIER" ;;
  }

    ################
    #---MEASURES---#
    ################

  measure: clicks {
    type: sum
    sql: ${TABLE}."CLICKS" ;;
    drill_fields: []
  }

  measure: impressions {
    type: sum
    sql: ${TABLE}."IMPRESSIONS" ;;
    drill_fields: []
  }

  measure: spend {
    type: sum
    precision: 2
    value_format: "$###,###"
    sql: ${TABLE}."SPEND" ;;
    drill_fields: []
  }

  measure: spend_MTD {
    type: sum
    precision: 2
    value_format: "$###,###"
    sql:
      CASE WHEN
      date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${day_raw})
      THEN ${TABLE}."SPEND" ELSE NULL END ;;
    drill_fields: []
  }

  measure: spend_acq {
    type: sum
    precision: 2
    value_format: "$###,###"
    sql: ${TABLE}."SPEND_ACQ" ;;
    drill_fields: []
  }

  measure: spend_acq_MTD {
    type: sum
    precision: 2
    value_format: "$###,###"
    sql:
      CASE WHEN
      date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${day_raw})
      THEN ${TABLE}."SPEND_ACQ" ELSE NULL END ;;
    drill_fields: []
  }

  measure: uniques {
    type: sum
    sql: ${TABLE}."UNIQUES" ;;
    drill_fields: []
  }

  measure: demo_form_submitted {
    type: sum
    sql: ${TABLE}."DEMO_FORM_SUBMITTED" ;;
    drill_fields: []
  }

  measure: demo_booked {
    type: sum
    sql: ${TABLE}."DEMO_BOOKED" ;;
    drill_fields: []
  }

  measure: demo_booked_MTD {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${day_raw})
    THEN ${TABLE}."DEMO_BOOKED" ELSE NULL END ;;
    drill_fields: []
  }

  measure: demo_completed {
    type: sum
    sql: ${TABLE}."DEMO_COMPLETED" ;;
    drill_fields: []
  }

  measure: demo_converted {
    type: sum
    sql: ${TABLE}."DEMO_CONVERTED" ;;
    drill_fields: []
  }

  measure: demo_closed {
    type: sum
    sql: ${TABLE}."DEMO_CLOSED" ;;
    drill_fields: []
  }

  measure: revenue {
    type: sum
    value_format: "$###,###.00"
    sql: ${TABLE}."REVENUE" ;;
    drill_fields: []
  }

  measure: CTR {
    type:  number
    value_format_name: percent_2
    sql: ${clicks}/NULLIF(${impressions},0) ;;
  }

  measure: CPC {
    type:  number
    value_format_name: usd
    sql: ${spend}/NULLIF(${clicks},0) ;;
  }

  measure: CPM {
    type:  number
    value_format_name: usd
    sql: ${spend}/NULLIF((${impressions}/1000),0) ;;
  }

  measure: cost_per_unique {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend}/NULLIF(${uniques},0) ;;
  }

  measure: cost_per_demo_form_submitted {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demo_form_submitted},0) ;;
    }

  measure: cost_per_demo_booked {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend}/NULLIF(${demo_booked},0) ;;
  }

  measure: cost_per_demo_booked_acq {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend_acq}/NULLIF(${demo_booked},0) ;;
  }

  measure: cost_per_demo_completed {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend}/NULLIF(${demo_completed},0) ;;
  }

  measure: cost_per_demo_completed_acq {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend_acq}/NULLIF(${demo_completed},0) ;;
  }

  measure: cost_per_demo_converted {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend}/NULLIF(${demo_converted},0) ;;
  }

  measure: cost_per_demo_converted_acq {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend_acq}/NULLIF(${demo_converted},0) ;;
  }

  measure: cost_per_demo_closed {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend}/NULLIF(${demo_closed},0) ;;
  }

  measure: cost_per_demo_closed_acq {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend_acq}/NULLIF(${demo_closed},0) ;;
  }

  measure: ratio_demo_booked_to_converted {
    type:  number
    value_format_name: percent_2
    sql: ${demo_converted}/NULLIF(${demo_booked},0) ;;
  }

  measure: ratio_demo_form_submitted_to_booked {
    type:  number
    value_format_name: percent_2
    sql: ${demo_booked}/NULLIF(${demo_form_submitted},0) ;;
  }

}

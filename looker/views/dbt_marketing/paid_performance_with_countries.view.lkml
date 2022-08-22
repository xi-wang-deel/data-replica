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

  dimension: ad_type {
    type: string
    sql: ${TABLE}."AD_TYPE" ;;
  }

  dimension: campaign_group {
    type: string
    sql: ${TABLE}."CAMPAIGN_GROUP" ;;
  }

  dimension: campaign_region {
    type: string
    sql: ${TABLE}."CAMPAIGN_REGION" ;;
  }

  dimension: d_clicks {
    type: number
    hidden:  yes
    sql: ${TABLE}."CLICKS" ;;
  }

  dimension: d_impressions {
    type: number
    hidden:  yes
    sql: ${TABLE}."IMPRESSIONS" ;;
  }

  dimension: d_spend {
    type: number
    hidden:  yes
    sql: ${TABLE}."SPEND" ;;
  }

  dimension: d_spend_acq {
    type: number
    hidden:  yes
    sql: ${TABLE}."SPEND_ACQ" ;;
  }

  dimension: d_uniques {
    type: number
    hidden:  yes
    sql: ${TABLE}."UNIQUES" ;;
  }

  dimension: d_leads {
    type: number
    hidden:  yes
    sql: ${TABLE}."LEADS" ;;
  }

  dimension: d_demos_booked {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEMOS_BOOKED" ;;
  }

  dimension: d_demos_completed {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEMOS_COMPLETED" ;;
  }

  dimension: d_sqos {
    type: number
    hidden:  yes
    sql: ${TABLE}."SQOS" ;;
  }

  dimension: d_closed {
    type: number
    hidden:  yes
    sql: ${TABLE}."CLOSED" ;;
  }

    ################
    #---MEASURES---#
    ################

  measure: clicks {
    type: sum
    sql: ${d_clicks} ;;
    drill_fields: []
  }

  measure: impressions {
    type: sum
    sql: ${d_impressions} ;;
    drill_fields: []
  }

  measure: spend {
    type: sum
    precision: 2
    value_format: "$###,###"
    sql: ${d_spend} ;;
    drill_fields: []
  }

  measure: spend_MTD {
    type: sum
    precision: 2
    value_format: "$###,###"
    sql:
      CASE WHEN
      date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${day_raw})
      THEN ${d_spend} ELSE NULL END ;;
    drill_fields: []
  }

  measure: spend_acq {
    type: sum
    precision: 2
    value_format: "$###,###"
    sql: ${d_spend_acq} ;;
    drill_fields: []
  }

  measure: spend_acq_MTD {
    type: sum
    precision: 2
    value_format: "$###,###"
    sql:
      CASE WHEN
      date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${day_raw})
      THEN ${d_spend_acq} ELSE NULL END ;;
    drill_fields: []
  }

  measure: uniques {
    type: sum
    sql: ${d_uniques} ;;
    drill_fields: []
  }

  measure: leads {
    type: sum
    sql: ${d_leads} ;;
    drill_fields: []
  }

  measure: demos_booked {
    type: sum
    sql: ${d_demos_booked} ;;
    drill_fields: []
  }

  measure: demos_booked_MTD {
    type: sum
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${day_raw})
    THEN ${d_demos_booked} ELSE NULL END ;;
    drill_fields: []
  }

  measure: demos_completed {
    type: sum
    sql: ${d_demos_completed} ;;
    drill_fields: []
  }

  measure: demos_converted {
    type: sum
    sql: ${d_sqos} ;;
    drill_fields: []
  }

  measure: demos_closed {
    type: sum
    sql: ${d_closed} ;;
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

  measure: cost_per_demo_booked {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend}/NULLIF(${demos_booked},0) ;;
  }

  measure: cost_per_demo_booked_acq {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend_acq}/NULLIF(${demos_booked},0) ;;
  }

  measure: cost_per_demo_completed {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend}/NULLIF(${demos_completed},0) ;;
  }

  measure: cost_per_demo_completed_acq {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend_acq}/NULLIF(${demos_completed},0) ;;
  }

  measure: cost_per_demo_converted {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend}/NULLIF(${demos_converted},0) ;;
  }

  measure: cost_per_demo_converted_acq {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend_acq}/NULLIF(${demos_converted},0) ;;
  }

  measure: cost_per_demo_closed {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend}/NULLIF(${demos_closed},0) ;;
  }

  measure: cost_per_demo_closed_acq {
    type:  number
    value_format: "$###,###.00"
    sql: ${spend_acq}/NULLIF(${demos_closed},0) ;;
  }

  measure: ratio_demo_booked_to_sqo {
    type:  number
    value_format_name: percent_2
    sql: ${demos_converted}/NULLIF(${demos_booked},0) ;;
  }

  measure: ratio_lead_to_demo_booked {
    type:  number
    value_format_name: percent_2
    sql: ${demos_booked}/NULLIF(${leads},0) ;;
  }

}

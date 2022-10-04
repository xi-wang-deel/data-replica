view: paid_ads_performance {
  sql_table_name: "DBT_MARKETING"."PAID_ADS_PERFORMANCE"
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

    dimension: ad_name {
      type: string
      sql: ${TABLE}."AD_NAME" ;;
    }

    dimension: campaign_name {
      type: string
      sql: ${TABLE}."CAMPAIGN" ;;
    }

    dimension: campaign_region {
      type: string
      sql: ${TABLE}."CAMPAIGN_REGION" ;;
    }

    dimension: tier {
    type: string
    sql: ${TABLE}."CAMPAIGN_TIER" ;;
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

    ################
    #---MEASURES---#
    ################

    measure: impressions {
      type: sum
      sql: ${TABLE}."IMPRESSIONS" ;;
      drill_fields: []
    }

    measure: clicks {
      type: sum
      sql: ${TABLE}."CLICKS" ;;
      drill_fields: []
    }

    measure: engagements {
      type: sum
      sql: ${TABLE}."ENGAGEMENTS" ;;
      drill_fields: []
    }

    measure: conversions {
      type: sum
      precision: 2
      sql: ${TABLE}."CONVERSIONS" ;;
      drill_fields: []
    }

    measure: spend {
      type: sum
      precision: 2
      value_format: "$###,###"
      sql: ${TABLE}."SPEND" ;;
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

    measure: CTR {
      type:  number
      value_format_name: percent_2
      sql: ${clicks}/NULLIF(${impressions},0) ;;
      drill_fields: []
    }

    measure: CPC {
      type:  number
      value_format_name: usd
      sql: ${spend}/NULLIF(${clicks},0) ;;
      drill_fields: []
    }

    measure: CPM {
      type:  number
      value_format_name: usd
      sql: ${spend}/NULLIF((${impressions}/1000),0) ;;
      drill_fields: []
    }

    measure: cost_per_demo_form_submitted {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demo_form_submitted},0) ;;
      drill_fields: []
    }

    measure: cost_per_demo_booked {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demo_booked},0) ;;
      drill_fields: []
    }

    measure: cost_per_demo_completed {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demo_completed},0) ;;
      drill_fields: []
    }

    measure: cost_per_demo_converted {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demo_converted},0) ;;
      drill_fields: []
    }

    measure: cost_per_demo_closed {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demo_closed},0) ;;
      drill_fields: []
    }

    measure: ratio_conversion_to_demo_booked {
      type:  number
      value_format_name: percent_2
      sql: ${demo_booked}/NULLIF(${conversions},0) ;;
      drill_fields: []
    }

    measure: ratio_demo_form_submitted_to_booked {
      type:  number
      value_format_name: percent_2
      sql: ${demo_booked}/NULLIF(${demo_form_submitted},0) ;;
      drill_fields: []
    }

    measure: ratio_demo_booked_to_converted {
      type:  number
      value_format_name: percent_2
      sql: ${demo_converted}/NULLIF(${demo_booked},0) ;;
      drill_fields: []
    }

    measure: ratio_demo_booked_to_closed {
      type:  number
      value_format_name: percent_2
      sql: ${demo_closed}/NULLIF(${demo_booked},0) ;;
      drill_fields: []
    }

  }
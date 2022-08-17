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

    dimension: d_impressions {
      type: number
      hidden:  yes
      sql: ${TABLE}."IMPRESSIONS" ;;
    }

    dimension: d_clicks {
      type: number
      hidden:  yes
      sql: ${TABLE}."CLICKS" ;;
    }

    dimension: d_engagements {
      type: number
      hidden:  yes
      sql: ${TABLE}."ENGAGEMENTS" ;;
    }

    dimension: d_conversions {
      type: number
      hidden:  yes
      sql: ${TABLE}."CONVERSIONS" ;;
    }

    dimension: d_spend {
      type: number
      hidden:  yes
      sql: ${TABLE}."SPEND" ;;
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

    dimension: d_demos_converted {
      type: number
      hidden:  yes
      sql: ${TABLE}."DEMOS_CONVERTED" ;;
    }

    dimension: d_demos_closed {
      type: number
      hidden:  yes
      sql: ${TABLE}."DEMOS_CLOSED" ;;
    }

  ############
  #---SETS---#
  ############

  set: detail {
    fields: [
      day_date,
      ad_name,
      channel
    ]
  }

    ################
    #---MEASURES---#
    ################

    measure: impressions {
      type: sum
      sql: ${d_impressions} ;;
      drill_fields: [detail*]
    }

    measure: clicks {
      type: sum
      sql: ${d_clicks} ;;
      drill_fields: [detail*]
    }

    measure: engagements {
      type: sum
      sql: ${d_engagements} ;;
      drill_fields: [detail*]
    }

    measure: conversions {
      type: sum
      precision: 2
      sql: ${d_conversions} ;;
      drill_fields: [detail*]
    }

    measure: spend {
      type: sum
      precision: 2
      value_format: "$###,###"
      sql: ${d_spend} ;;
      drill_fields: [detail*]
    }

    measure: leads {
      type: sum
      sql: ${d_leads} ;;
      drill_fields: [detail*]
    }

    measure: demos_booked {
      type: sum
      sql: ${d_demos_booked} ;;
      drill_fields: [detail*]
    }

    measure: demos_completed {
      type: sum
      sql: ${d_demos_completed} ;;
      drill_fields: [detail*]
    }

    measure: demos_converted {
      type: sum
      sql: ${d_demos_converted} ;;
      drill_fields: [detail*]
    }

    measure: demos_closed {
      type: sum
      sql: ${d_demos_closed} ;;
      drill_fields: [detail*]
    }

    measure: CTR {
      type:  number
      value_format_name: percent_2
      sql: ${clicks}/NULLIF(${impressions},0) ;;
      drill_fields: [detail*]
    }

    measure: CPC {
      type:  number
      value_format_name: usd
      sql: ${spend}/NULLIF(${clicks},0) ;;
      drill_fields: [detail*]
    }

    measure: CPM {
      type:  number
      value_format_name: usd
      sql: ${spend}/NULLIF((${impressions}/1000),0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_lead {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${leads},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_booked {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demos_booked},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_completed {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demos_completed},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_converted {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demos_converted},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_closed {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demos_closed},0) ;;
      drill_fields: [detail*]
    }

    measure: ratio_conversion_to_demo_booked {
      type:  number
      value_format_name: percent_2
      sql: ${demos_booked}/NULLIF(${conversions},0) ;;
      drill_fields: [detail*]
    }

    measure: ratio_demo_booked_to_converted {
      type:  number
      value_format_name: percent_2
      sql: ${demos_converted}/NULLIF(${demos_booked},0) ;;
      drill_fields: [detail*]
    }

    measure: ratio_demo_booked_to_closed {
      type:  number
      value_format_name: percent_2
      sql: ${demos_closed}/NULLIF(${demos_booked},0) ;;
      drill_fields: [detail*]
    }

  }
view: paid_ads_performance {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing.paid_ads_performance
    -- if prod -- analytics.dbt_marketing.paid_ads_performance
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
    sql: ${TABLE}."TIER" ;;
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

    dimension: has_hr_demo {
      type: string
      sql: ${TABLE}."HAS_HR_DEMO" ;;
    }

    dimension: channel_group {
    type: string
    sql: ${TABLE}."CHANNEL_GROUP" ;;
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

    measure: object_created {
      type: sum
      sql: ${TABLE}."OBJECT_CREATED" ;;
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

    measure: converted_to_opp {
      type: sum
      sql: ${TABLE}."CONVERTED_TO_OPP" ;;
      drill_fields: []
    }

    measure: opp_closed_won {
      type: sum
      sql: ${TABLE}."OPP_CLOSED_WON" ;;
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

    measure: cost_per_object_created {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${object_created},0) ;;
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

    measure: cost_per_converted_to_opp {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${converted_to_opp},0) ;;
      drill_fields: []
    }

    measure: cost_per_opp_closed_won {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${opp_closed_won},0) ;;
      drill_fields: []
    }

    measure: ratio_conversion_to_demo_booked {
      type:  number
      value_format_name: percent_2
      sql: ${demo_booked}/NULLIF(${conversions},0) ;;
      drill_fields: []
    }

    measure: ratio_object_created_to_demo_booked {
      type:  number
      value_format_name: percent_2
      sql: ${demo_booked}/NULLIF(${object_created},0) ;;
      drill_fields: []
    }

    measure: ratio_object_created_to_converted_to_opp {
    type: number
    value_format_name: percent_2
    sql: ${converted_to_opp}/NULLIF(${object_created},0) ;;
    }

    measure: ratio_demo_booked_to_converted_to_opp {
      type:  number
      value_format_name: percent_2
      sql: ${converted_to_opp}/NULLIF(${demo_booked},0) ;;
      drill_fields: []
    }

    measure: ratio_demo_booked_to_opp_closed_won {
      type:  number
      value_format_name: percent_2
      sql: ${opp_closed_won}/NULLIF(${demo_booked},0) ;;
      drill_fields: []
    }

  }

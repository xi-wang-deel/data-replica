view: paid_performance {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing.paid_performance
    -- if prod -- analytics.dbt_marketing.paid_performance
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

    dimension: channel_group {
    type: string
    sql: ${TABLE}."CHANNEL_GROUP" ;;
  }

  dimension: channel {
      type: string
      sql: ${TABLE}."CHANNEL" ;;
    }

    dimension: has_spending_campaign {
      type: yesno
      sql: iff(${TABLE}."DAYS_SINCE_LATEST_SPEND" is not null, true, false);;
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

    dimension: campaign_group_bod {
      type: string
      sql: case
          when ${campaign_group} in ('acquisition','other') then 'acquisition'
          when ${campaign_group} in ('awareness') then 'awareness'
          end
    ;;
    }

    dimension: campaign_region {
      type: string
      sql: ${TABLE}."CAMPAIGN_REGION" ;;
    }

    dimension: tier {
    type: string
    sql: ${TABLE}."TIER" ;;
    }

    dimension: campaign_status {
      type: string
      sql: ${TABLE}."CAMPAIGN_STATUS" ;;
    }

    dimension: day_of_campaign {
      type: number
      sql: ${TABLE}."DAY_OF_CAMPAIGN" ;;
    }

    dimension: latest_day_of_campaign {
      type: number
      sql: ${TABLE}."LATEST_DAY_OF_CAMPAIGN" ;;
    }

    dimension: cumulative_spend {
      group_label: "Cumulative metrics"
      type: number
      value_format: "$###,###.00"
      sql: ${TABLE}."CUMULATIVE_SPEND" ;;
    }

    dimension: cumulative_demo_booked {
      group_label: "Cumulative metrics"
      type: number
      sql: ${TABLE}."CUMULATIVE_DEMO_BOOKED" ;;
    }

    dimension: cumulative_converted_to_opp {
      group_label: "Cumulative metrics"
      type: number
      sql: ${TABLE}."CUMULATIVE_CONVERTED_TO_OPP" ;;
    }

    dimension: spend_since_latest_conversion {
      group_label: "Cumulative metrics"
      type: number
      value_format: "$###,###.00"
      sql: ${TABLE}."SPEND_SINCE_LATEST_CONVERSION" ;;
    }

    dimension: days_since_latest_conversion {
      group_label: "Cumulative metrics"
      type: number
      sql: ${TABLE}."DAYS_SINCE_LATEST_CONVERSION" ;;
    }

    dimension: days_since_latest_spend {
      group_label: "Cumulative metrics"
      type: number
      sql: ${TABLE}."DAYS_SINCE_LATEST_SPEND" ;;
    }

    dimension: cumulative_cost_per_demo {
      group_label: "Cumulative metrics"
      type: number
      value_format: "$###,###.00"
      sql: ${cumulative_spend} / iff(${cumulative_demo_booked} = 0, null, ${cumulative_demo_booked}) ;;
    }

    dimension: cumulative_cost_per_converted_to_opp {
      group_label: "Cumulative metrics"
      type: number
      value_format: "$###,###.00"
      sql: ${cumulative_spend} / iff(${cumulative_converted_to_opp} = 0, null, ${cumulative_converted_to_opp}) ;;
    }

    parameter: measure_selector {
      type: string
      allowed_value: { label: "Spend" value: "spend" }
      allowed_value: { label: "Spend MTD" value: "spend_mtd" }
      allowed_value: { label: "Spend Acq" value: "spend_acq" }
      allowed_value: { label: "Spend Acq MTD" value: "spend_acq_mtd" }
      allowed_value: { label: "Object Created" value: "object_created" }
      allowed_value: { label: "Demo Booked" value: "demo_booked" }
      allowed_value: { label: "Demo Booked MTD" value: "demo_booked_mtd" }
      allowed_value: { label: "Converted to Opp" value: "converted_to_opp" }
      allowed_value: { label: "Converted to Opp MTD" value: "converted_to_opp_mtd" }
      allowed_value: { label: "Cost per Demo Booked Acq" value: "cost_per_demo_booked_acq" }
      allowed_value: { label: "Cost per Converted to Opp Acq" value: "cost_per_converted_to_opp_acq" }
      allowed_value: { label: "Ratio Demo Booked to Converted to Opp" value: "ratio_demo_booked_to_converted_to_opp" }
    }

    measure: metric {
      label_from_parameter: measure_selector
      type: number
      sql:
        CASE
        WHEN {% parameter measure_selector %} = 'spend' THEN ${spend}
        WHEN {% parameter measure_selector %} = 'spend_mtd' THEN ${spend_MTD}
        WHEN {% parameter measure_selector %} = 'spend_acq' THEN ${spend_acq}
        WHEN {% parameter measure_selector %} = 'spend_acq_mtd' THEN ${spend_acq_MTD}
        WHEN {% parameter measure_selector %} = 'object_created' THEN ${object_created}
        WHEN {% parameter measure_selector %} = 'demo_booked' THEN ${demo_booked}
        WHEN {% parameter measure_selector %} = 'demo_booked_mtd' THEN ${demo_booked_MTD}
        WHEN {% parameter measure_selector %} = 'converted_to_opp' THEN ${converted_to_opp}
        WHEN {% parameter measure_selector %} = 'converted_to_opp_mtd' THEN ${converted_to_opp_MTD}
        WHEN {% parameter measure_selector %} = 'cost_per_demo_booked_acq' THEN ${cost_per_demo_booked_acq}
        WHEN {% parameter measure_selector %} = 'cost_per_converted_to_opp_acq' THEN ${cost_per_converted_to_opp_acq}
        WHEN {% parameter measure_selector %} = 'ratio_demo_booked_to_converted_to_opp' THEN ${ratio_demo_booked_to_converted_to_opp}
        ELSE NULL
      END ;;
    }

  #########################
  #---CUSTOM DIMENSIONS---#
  #########################

  dimension: day_channel_campaign {
    type: string
    hidden: yes
    sql: concat(${channel}, '-', ${campaign}, '-', ${day_date});;
    primary_key: yes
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

    measure: demo_booked_MTD {
      type: sum
      sql:
          CASE WHEN
          date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${day_raw})
          THEN ${TABLE}."DEMO_BOOKED" ELSE NULL END ;;
      drill_fields: []
    }

    measure: hr_demo_booked {
      type: sum
      sql: ${TABLE}."HR_DEMO_BOOKED" ;;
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

    measure: converted_to_opp_MTD {
      type: sum
      sql:
          CASE WHEN
          date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${day_raw})
          THEN ${TABLE}."CONVERTED_TO_OPP" ELSE NULL END ;;
      drill_fields: []
    }

    measure: hr_demo_converted_to_opp {
      type: sum
      sql: ${TABLE}."HR_DEMO_CONVERTED_TO_OPP" ;;
      drill_fields: []
    }

    measure: opp_closed_won {
      type: sum
      sql: ${TABLE}."OPP_CLOSED_WON" ;;
      drill_fields: []
    }

    measure: resources_downloaded {
      type: sum
      sql: ${TABLE}."RESOURCES_DOWNLOADED" ;;
      drill_fields: []
    }

    measure: cost_per_resource_download {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${resources_downloaded},0) ;;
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

    measure: cost_per_unique {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${uniques},0) ;;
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

    measure: cost_per_demo_booked_acq {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend_acq}/NULLIF(${demo_booked},0) ;;
      drill_fields: []
    }

    measure: cost_per_demo_completed {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demo_completed},0) ;;
      drill_fields: []
    }

    measure: cost_per_demo_completed_acq {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend_acq}/NULLIF(${demo_completed},0) ;;
      drill_fields: []
    }

    measure: cost_per_converted_to_opp {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${converted_to_opp},0) ;;
      drill_fields: []
    }

    measure: cost_per_converted_to_opp_acq {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend_acq}/NULLIF(${converted_to_opp},0) ;;
      drill_fields: []
    }

    measure: cost_per_opp_closed_won {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${opp_closed_won},0) ;;
      drill_fields: []
    }

    measure: cost_per_opp_closed_won_acq {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend_acq}/NULLIF(${opp_closed_won},0) ;;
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

    measure: total_cumulative_spend {
      value_format: "$###,###.00"
      type: sum
      sql: ${cumulative_spend} ;;
      drill_fields: []
    }

    measure: total_cumulative_demo_booked {
      type: sum
      sql: ${cumulative_demo_booked} ;;
      drill_fields: []
    }

    measure: total_cumulative_converted_to_opp {
      type: sum
      sql: ${cumulative_converted_to_opp} ;;
      drill_fields: []
    }

  }

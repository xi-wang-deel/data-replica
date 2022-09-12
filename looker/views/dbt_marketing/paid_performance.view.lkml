view: paid_performance {
  sql_table_name: "DBT_MARKETING"."PAID_PERFORMANCE"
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

    dimension: cumulative_demo_converted {
      group_label: "Cumulative metrics"
      type: number
      sql: ${TABLE}."CUMULATIVE_DEMO_CONVERTED" ;;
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

    dimension: cumulative_cost_per_demo_converted {
      group_label: "Cumulative metrics"
      type: number
      value_format: "$###,###.00"
      sql: ${cumulative_spend} / iff(${cumulative_demo_converted} = 0, null, ${cumulative_demo_converted}) ;;
    }

    parameter: measure_selector {
      type: string
      allowed_value: { label: "Spend" value: "spend" }
      allowed_value: { label: "Spend MTD" value: "spend_mtd" }
      allowed_value: { label: "Spend Acq" value: "spend_acq" }
      allowed_value: { label: "Spend Acq MTD" value: "spend_acq_mtd" }
      allowed_value: { label: "Demo Form Submitted" value: "demo_form_submitted" }
      allowed_value: { label: "Demo Booked" value: "demo_booked" }
      allowed_value: { label: "Demo Booked MTD" value: "demo_booked_mtd" }
      allowed_value: { label: "Demo Converted" value: "demo_converted" }
      allowed_value: { label: "Demo Converted MTD" value: "demo_converted_mtd" }
      allowed_value: { label: "Cost per Demo Booked" value: "cost_per_demo_booked" }
      allowed_value: { label: "Cost per Demo Converted" value: "cost_per_demo_converted" }
      allowed_value: { label: "Ratio Demo Booked to Converted" value: "ratio_demo_booked_to_converted" }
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
        WHEN {% parameter measure_selector %} = 'demo_form_submitted' THEN ${demo_form_submitted}
        WHEN {% parameter measure_selector %} = 'demo_booked' THEN ${demo_booked}
        WHEN {% parameter measure_selector %} = 'demo_booked_mtd' THEN ${demo_booked_MTD}
        WHEN {% parameter measure_selector %} = 'demo_converted' THEN ${demo_converted}
        WHEN {% parameter measure_selector %} = 'demo_converted_mtd' THEN ${demo_converted_MTD}
        WHEN {% parameter measure_selector %} = 'cost_per_demo_booked' THEN ${cost_per_demo_booked}
        WHEN {% parameter measure_selector %} = 'cost_per_demo_converted' THEN ${cost_per_demo_converted}
        WHEN {% parameter measure_selector %} = 'ratio_demo_booked_to_converted' THEN ${ratio_demo_booked_to_converted}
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

  ############
  #---SETS---#
  ############

  set: detail {
    fields: [
      day_date,
      channel,
      campaign,
      campaign_type,
      campaign_group,
      campaign_region,
      campaign_status,
      spend,
      spend_acq,
      demo_booked,
      spend_MTD,
      spend_acq_MTD,
      demo_booked_MTD
    ]
  }

    ################
    #---MEASURES---#
    ################

    measure: clicks {
      type: sum
      sql: ${TABLE}."CLICKS" ;;
      drill_fields: [detail*]
    }

    measure: impressions {
      type: sum
      sql: ${TABLE}."IMPRESSIONS" ;;
      drill_fields: [detail*]
    }

    measure: engagements {
      type: sum
      sql: ${TABLE}."ENGAGEMENTS" ;;
      drill_fields: [detail*]
    }

    measure: conversions {
      type: sum
      precision: 2
      sql: ${TABLE}."CONVERSIONS" ;;
      drill_fields: [detail*]
    }

    measure: spend {
      type: sum
      precision: 2
      value_format: "$###,###"
      sql: ${TABLE}."SPEND" ;;
      drill_fields: [channel,spend]
    }

    measure: spend_MTD {
      type: sum
      precision: 2
      value_format: "$###,###"
      sql:
      CASE WHEN
      date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${day_raw})
      THEN ${TABLE}."SPEND" ELSE NULL END ;;
      drill_fields: [channel,spend_MTD]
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
      drill_fields: [detail*]
    }

    measure: demo_form_submitted {
      type: sum
      sql: ${TABLE}."DEMO_FORM_SUBMITTED" ;;
      drill_fields: [detail*]
    }

    measure: demo_booked {
      type: sum
      sql: ${TABLE}."DEMO_BOOKED" ;;
      drill_fields: [detail*]
    }

    measure: demo_booked_MTD {
      type: sum
      sql:
          CASE WHEN
          date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${day_raw})
          THEN ${TABLE}."DEMO_BOOKED" ELSE NULL END ;;
      drill_fields: [detail*]
    }

    measure: demo_completed {
      type: sum
      sql: ${TABLE}."DEMO_COMPLETED" ;;
      drill_fields: [detail*]
    }

    measure: demo_converted {
      type: sum
      sql: ${TABLE}."DEMO_CONVERTED" ;;
      drill_fields: [detail*]
    }

    measure: demo_converted_MTD {
      type: sum
      sql:
          CASE WHEN
          date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${day_raw})
          THEN ${TABLE}."DEMO_CONVERTED" ELSE NULL END ;;
      drill_fields: [detail*]
    }

    measure: demo_closed {
      type: sum
      sql: ${TABLE}."DEMO_CLOSED" ;;
      drill_fields: [detail*]
    }

    measure: resources_downloaded {
      type: sum
      sql: ${TABLE}."RESOURCES_DOWNLOADED" ;;
      drill_fields: [detail*]
    }

    measure: cost_per_resource_download {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${resources_downloaded},0) ;;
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

    measure: cost_per_unique {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${uniques},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_form_submitted {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demo_form_submitted},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_booked {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demo_booked},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_booked_acq {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend_acq}/NULLIF(${demo_booked},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_completed {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demo_completed},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_completed_acq {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend_acq}/NULLIF(${demo_completed},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_converted {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demo_converted},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_converted_acq {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend_acq}/NULLIF(${demo_converted},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_closed {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demo_closed},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_closed_acq {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend_acq}/NULLIF(${demo_closed},0) ;;
      drill_fields: [detail*]
    }

    measure: ratio_conversion_to_demo_booked {
      type:  number
      value_format_name: percent_2
      sql: ${demo_booked}/NULLIF(${conversions},0) ;;
      drill_fields: [detail*]
    }

    measure: ratio_demo_form_submitted_to_booked {
      type:  number
      value_format_name: percent_2
      sql: ${demo_booked}/NULLIF(${demo_form_submitted},0) ;;
      drill_fields: [detail*]
    }

    measure: ratio_demo_booked_to_converted {
      type:  number
      value_format_name: percent_2
      sql: ${demo_converted}/NULLIF(${demo_booked},0) ;;
      drill_fields: [detail*]
    }

    measure: total_cumulative_spend {
      value_format: "$###,###.00"
      type: sum
      sql: ${cumulative_spend} ;;
      drill_fields: [detail*]
    }

    measure: total_cumulative_demo_booked {
      type: sum
      sql: ${cumulative_demo_booked} ;;
      drill_fields: [detail*]
    }

    measure: total_cumulative_demo_converted {
      type: sum
      sql: ${cumulative_demo_converted} ;;
      drill_fields: [detail*]
    }

  }

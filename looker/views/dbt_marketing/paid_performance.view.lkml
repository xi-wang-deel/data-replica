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

    dimension: d_spend_acq {
      type: number
      hidden:  yes
      sql: ${TABLE}."SPEND_ACQ" ;;
    }

    dimension: cumulative_spend {
      group_label: "Cumulative metrics"
      type: number
      value_format: "$###,###.00"
      sql: ${TABLE}."CUMULATIVE_SPEND" ;;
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

    dimension: cumulative_demos_booked {
      group_label: "Cumulative metrics"
      type: number
      sql: ${TABLE}."CUMULATIVE_DEMOS_BOOKED" ;;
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

    dimension: cumulative_sqos {
      group_label: "Cumulative metrics"
      type: number
      sql: ${TABLE}."CUMULATIVE_SQOS" ;;
    }

    dimension: d_closed {
      type: number
      hidden:  yes
      sql: ${TABLE}."CLOSED" ;;
    }

    dimension: d_resources_downloaded {
      type: number
      hidden:  yes
      sql: ${TABLE}."RESOURCES_DOWNLOADED" ;;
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
      sql: ${cumulative_spend} / iff(${cumulative_demos_booked} = 0, null, ${cumulative_demos_booked}) ;;
    }

    dimension: cumulative_cost_per_sqo {
      group_label: "Cumulative metrics"
      type: number
      value_format: "$###,###.00"
      sql: ${cumulative_spend} / iff(${cumulative_sqos} = 0, null, ${cumulative_sqos}) ;;
    }

    parameter: measure_selector {
      type: string
      allowed_value: { label: "Spend" value: "spend" }
      allowed_value: { label: "Spend MTD" value: "spend_mtd" }
      allowed_value: { label: "Spend Acq" value: "spend_acq" }
      allowed_value: { label: "Spend Acq MTD" value: "spend_acq_mtd" }
      allowed_value: { label: "Leads" value: "leads" }
      allowed_value: { label: "Demo Booked" value: "demos_booked" }
      allowed_value: { label: "Demo Booked MTD" value: "demos_booked_mtd" }
      allowed_value: { label: "SQO" value: "demos_converted" }
      allowed_value: { label: "SQO MTD" value: "demos_converted_mtd" }
      allowed_value: { label: "Cost per Demo Booked" value: "cost_per_demo_booked" }
      allowed_value: { label: "Cost per Demo Converted" value: "cost_per_demo_converted" }
      allowed_value: { label: "Ratio Demo to SQO" value: "ratio_demo_booked_to_sqo" }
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
        WHEN {% parameter measure_selector %} = 'leads' THEN ${leads}
        WHEN {% parameter measure_selector %} = 'demos_booked' THEN ${demos_booked}
        WHEN {% parameter measure_selector %} = 'demos_booked_mtd' THEN ${demos_booked_MTD}
        WHEN {% parameter measure_selector %} = 'demos_converted' THEN ${demos_converted}
        WHEN {% parameter measure_selector %} = 'demos_converted_mtd' THEN ${demos_converted_MTD}
        WHEN {% parameter measure_selector %} = 'cost_per_demo_booked' THEN ${cost_per_demo_booked}
        WHEN {% parameter measure_selector %} = 'cost_per_demo_converted' THEN ${cost_per_demo_converted}
        WHEN {% parameter measure_selector %} = 'ratio_demo_booked_to_sqo' THEN ${ratio_demo_booked_to_sqo}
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
      d_demos_booked,
      spend_MTD,
      spend_acq_MTD,
      demos_booked_MTD
    ]
  }

    ################
    #---MEASURES---#
    ################

    measure: clicks {
      type: sum
      sql: ${d_clicks} ;;
      drill_fields: [detail*]
    }

    measure: impressions {
      type: sum
      sql: ${d_impressions} ;;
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
      drill_fields: [channel,spend]
    }

    measure: spend_acq {
      type: sum
      precision: 2
      value_format: "$###,###"
      sql: ${d_spend_acq} ;;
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
      drill_fields: [channel,spend_MTD]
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

    measure: demos_booked_MTD {
      type: sum
      sql:
          CASE WHEN
          date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${day_raw})
          THEN ${d_demos_booked} ELSE NULL END ;;
      drill_fields: [detail*]
    }

    measure: demos_completed {
      type: sum
      sql: ${d_demos_completed} ;;
      drill_fields: [detail*]
    }

    measure: demos_converted {
      type: sum
      sql: ${d_sqos} ;;
      drill_fields: [detail*]
    }

    measure: demos_converted_MTD {
      type: sum
      sql:
          CASE WHEN
          date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${day_raw})
          THEN ${d_sqos} ELSE NULL END ;;
      drill_fields: [detail*]
    }

    measure: demos_closed {
      type: sum
      sql: ${d_closed} ;;
      drill_fields: [detail*]
    }

    measure: resources_downloaded {
      type: sum
      sql: ${d_resources_downloaded} ;;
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

    measure: cost_per_demo_booked {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demos_booked},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_booked_acq {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend_acq}/NULLIF(${demos_booked},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_completed {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demos_completed},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_completed_acq {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend_acq}/NULLIF(${demos_completed},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_converted {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demos_converted},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_converted_acq {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend_acq}/NULLIF(${demos_converted},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_closed {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend}/NULLIF(${demos_closed},0) ;;
      drill_fields: [detail*]
    }

    measure: cost_per_demo_closed_acq {
      type:  number
      value_format: "$###,###.00"
      sql: ${spend_acq}/NULLIF(${demos_closed},0) ;;
      drill_fields: [detail*]
    }

    measure: ratio_conversion_to_demo_booked {
      type:  number
      value_format_name: percent_2
      sql: ${demos_booked}/NULLIF(${conversions},0) ;;
      drill_fields: [detail*]
    }

    measure: ratio_lead_to_demo_booked {
      type:  number
      value_format_name: percent_2
      sql: ${demos_booked}/NULLIF(${leads},0) ;;
      drill_fields: [detail*]
    }

    measure: ratio_demo_booked_to_sqo {
      type:  number
      value_format_name: percent_2
      sql: ${demos_converted}/NULLIF(${demos_booked},0) ;;
      drill_fields: [detail*]
    }

    measure: total_cumulative_spend {
      value_format: "$###,###.00"
      type: sum
      sql: ${cumulative_spend} ;;
      drill_fields: [detail*]
    }

    measure: total_cumulative_demos {
      type: sum
      sql: ${cumulative_demos_booked} ;;
      drill_fields: [detail*]
    }

    measure: total_cumulative_sqos {
      type: sum
      sql: ${cumulative_sqos} ;;
      drill_fields: [detail*]
    }

  }

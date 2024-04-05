view: emails {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing.emails
    -- if prod -- analytics.dbt_marketing.emails
    ;;

  dimension: email_campaign_id {
    type: number
    sql: ${TABLE}."EMAIL_CAMPAIGN_ID" ;;
  }

  dimension: email_chain_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."EMAIL_CHAIN_ID" ;;
  }

  dimension: source {
    type: string
    sql: ${TABLE}."SOURCE" ;;
  }

  ################
  #--TIMESTAMPS--#
  ################

  dimension_group: sent {
    view_label: "Timestamps"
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
    sql: CAST(${TABLE}."SENT_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: delivered {
    view_label: "Timestamps"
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
    sql: CAST(${TABLE}."DELIVERED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: opened {
    view_label: "Timestamps"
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
    sql: CAST(${TABLE}."OPENED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: clicked {
    view_label: "Timestamps"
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
    sql: CAST(${TABLE}."CLICKED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: bounced {
    view_label: "Timestamps"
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
    sql: CAST(${TABLE}."BOUNCED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: marked_spam {
    view_label: "Timestamps"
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
    sql: CAST(${TABLE}."MARKED_SPAM_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: opted_out {
    view_label: "Timestamps"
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
    sql: CAST(${TABLE}."OPTED_OUT_AT" AS TIMESTAMP_NTZ) ;;
  }

  #####################################
  #--PARAMETERS & DYNAMIC DIMENSIONS--#
  #####################################

  parameter: period_component {
    group_label: "Parameters"
    type: string
    allowed_value: {label: "Day" value: "Day"}
    allowed_value: {label: "Week" value: "Week"}
    allowed_value: {label: "Month" value: "Month"}
    allowed_value: {label: "Quarter" value: "Quarter"}
  }

  dimension: d_sent_date {
    group_label: "Dynamic Dimension"
    description: "Dynamic sent date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Day' then  ${sent_date}
        when {% parameter period_component %} = 'Week' then  ${sent_week}
        when {% parameter period_component %} = 'Month' then ${sent_month}
        when {% parameter period_component %} = 'Quarter' then ${sent_quarter}
      end ;;
  }

  ##############
  #--MEASURES--#
  ##############

  measure: num_sent {
    type: count
    drill_fields: []
  }

  measure: num_delivered {
    type: count
    filters: [
      delivered_date: "-NULL"
    ]
  }

  measure: num_opened {
    type: count
    filters: [
      opened_date: "-NULL"
    ]
  }

  measure: num_clicked {
    type: count
    filters: [
      clicked_date: "-NULL"
    ]
  }

  measure: num_bounced {
    type: count
    filters: [
      bounced_date: "-NULL"
    ]
  }

  measure: num_opted_out {
    type: count
    filters: [
      opted_out_date: "-NULL"
    ]
  }

  measure: num_marked_spam {
    type: count
    filters: [
      marked_spam_date: "-NULL"
    ]
  }

  ############
  #--RATIOS--#
  ############

  measure: ratio_sent_to_delivered {
    group_label: "Ratios"
    label: "Delivery Rate"
    type: number
    sql: 1.0 * ${num_delivered} / nullif(${num_sent}, 0) ;;
    value_format_name: percent_2
  }

  measure: ratio_delivered_to_opened {
    group_label: "Ratios"
    label: "Open Rate"
    type: number
    sql: 1.0 * ${num_opened} / nullif(${num_delivered}, 0) ;;
    value_format_name: percent_2
  }

  measure: ratio_delivered_to_clicked {
    group_label: "Ratios"
    label: "Click Rate"
    type: number
    sql: 1.0 * ${num_clicked} / nullif(${num_delivered}, 0) ;;
    value_format_name: percent_2
  }

  measure: ratio_sent_to_clicked {
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_clicked} / nullif(${num_sent}, 0) ;;
    value_format_name: percent_2
  }

  measure: ratio_sent_to_bounced {
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_bounced} / nullif(${num_sent}, 0) ;;
    value_format_name: percent_2
  }

  measure: ratio_sent_to_opted_out {
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_opted_out} / nullif(${num_sent}, 0) ;;
    value_format_name: percent_2
  }

  measure: ratio_sent_to_marked_spam {
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_marked_spam} / nullif(${num_sent}, 0) ;;
    value_format_name: percent_2
  }

  measure: ratio_opened_to_clicked {
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_clicked} / nullif(${num_opened}, 0) ;;
    value_format_name: percent_2
  }
}

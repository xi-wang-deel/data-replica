view: emails {
  sql_table_name: "DBT_MARKETING"."EMAILS"
    ;;

  dimension_group: bounced {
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

  dimension_group: clicked {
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

  dimension_group: delivered {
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

  dimension: email_campaign_id {
    type: number
    sql: ${TABLE}."EMAIL_CAMPAIGN_ID" ;;
  }

  dimension: email_chain_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."EMAIL_CHAIN_ID" ;;
  }

  dimension_group: marked_spam {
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

  dimension_group: opened {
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

  dimension_group: opted_out {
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

  dimension_group: sent {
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

  dimension: source {
    type: string
    sql: ${TABLE}."SOURCE" ;;
  }

  measure: num_emails {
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

  measure: opened_ratio {
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_opened} / nullif(${num_emails}, 0) ;;
    value_format_name: percent_1
  }

  measure: clicked_ratio {
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_clicked} / nullif(${num_emails}, 0) ;;
    value_format_name: percent_1
  }

  measure: bounced_ratio {
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_bounced} / nullif(${num_emails}, 0) ;;
    value_format_name: percent_1
  }

  measure: opted_out_ratio {
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_opted_out} / nullif(${num_emails}, 0) ;;
    value_format_name: percent_1
  }

  measure: marked_spam_ratio {
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_marked_spam} / nullif(${num_emails}, 0) ;;
    value_format_name: percent_1
  }

  measure: delivered_ratio {
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_delivered} / nullif(${num_emails}, 0) ;;
    value_format_name: percent_1
  }

  measure: click_to_open_ratio {
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_opened} / nullif(${num_clicked}, 0) ;;
    value_format_name: percent_1
  }

  measure: deliver_to_click_ratio {
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_clicked} / nullif(${num_delivered}, 0) ;;
    value_format_name: percent_1
  }
}

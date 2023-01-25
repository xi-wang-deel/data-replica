view: time_to_reply {
  sql_table_name: "DBT_SUCCESS"."TIME_TO_REPLY"
    ;;

  dimension: timetoreply_id {
    type: string
    hidden: yes
    sql: ${TABLE}."TIMETOREPLY_ID" ;;
  }

  dimension_group: dt {
    type: time
    label: "Analysed"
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
    sql: ${TABLE}."DT" ;;
  }

  dimension: email_address {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: email_address_clean {
    label: "Email address"
    hidden: yes
    type: string
    sql: split_part(${email_address}, ' ', 1) ;;

  }

##### EMAILS
  dimension: emails_received_first {
    type: number
    sql: ${TABLE}."EMAILS_RECEIVED_FIRST" ;;
    group_label: "Dimensions - emails"
  }

  measure: sum_emails_received_first {
    type: sum
    sql: ${emails_received_first} ;;
    group_label: "Metrics - emails"
  }

  dimension: emails_received_follow_ups {
    type: number
    sql: ${TABLE}."EMAILS_RECEIVED_FOLLOW_UPS" ;;
    group_label: "Dimensions - emails"
  }

  measure: sum_emails_received_follow_ups {
    type: sum
    sql: ${emails_received_follow_ups} ;;
    group_label: "Metrics - emails"
  }

  dimension: emails_received_forwards {
    type: number
    sql: ${TABLE}."EMAILS_RECEIVED_FORWARDS" ;;
    group_label: "Dimensions - emails"
  }

  measure: sum_emails_received_forwards {
    type: sum
    sql: ${emails_received_forwards} ;;
    group_label: "Metrics - emails"
  }

  dimension: emails_received_replies {
    type: number
    sql: ${TABLE}."EMAILS_RECEIVED_REPLIES" ;;
    group_label: "Dimensions - emails"
  }

  measure: sum_emails_received_replies {
    type: sum
    sql: ${emails_received_replies} ;;
    group_label: "Metrics - emails"
  }

  dimension: emails_received_total {
    type: number
    sql: ${TABLE}."EMAILS_RECEIVED_TOTAL" ;;
    group_label: "Dimensions - emails"
  }

  measure: sum_emails_received_total {
    type: sum
    sql: ${emails_received_total} ;;
    group_label: "Metrics - emails"
  }

  dimension: emails_sent_first {
    type: number
    sql: ${TABLE}."EMAILS_SENT_FIRST" ;;
    group_label: "Dimensions - emails"
  }

  measure: sum_emails_sent_first {
    type: sum
    sql: ${emails_sent_first} ;;
    group_label: "Metrics - emails"
  }

  dimension: emails_sent_follow_ups {
    type: number
    sql: ${TABLE}."EMAILS_SENT_FOLLOW_UPS" ;;
    group_label: "Dimensions - emails"
  }

  measure: sum_emails_sent_follow_ups {
    type: sum
    sql: ${emails_sent_follow_ups} ;;
    group_label: "Metrics - emails"
  }

  dimension: emails_sent_forwards {
    type: number
    sql: ${TABLE}."EMAILS_SENT_FORWARDS" ;;
    group_label: "Dimensions - emails"
  }

  measure: sum_emails_sent_forwards {
    type: sum
    sql: ${emails_sent_forwards} ;;
    group_label: "Metrics - emails"
  }

  dimension: emails_sent_replies {
    type: number
    sql: ${TABLE}."EMAILS_SENT_REPLIES" ;;
    group_label: "Dimensions - emails"
  }

  measure: sum_emails_sent_replies {
    type: sum
    sql: ${emails_sent_replies} ;;
    group_label: "Metrics - emails"
  }

  dimension: emails_sent_total {
    type: number
    sql: ${TABLE}."EMAILS_SENT_TOTAL" ;;
    group_label: "Dimensions - emails"
  }

  measure: sum_emails_sent_total {
    type: sum
    sql: ${emails_sent_total} ;;
    group_label: "Metrics - emails"
  }

##### CONVERSATIONS
  dimension: conversations_inbound {
    type: number
    sql: ${TABLE}."CONVERSATIONS_INBOUND" ;;
    group_label: "Dimensions - conversations"
  }

  measure: sum_conversations_inbound {
    type: sum
    sql:  ${conversations_inbound} ;;
    group_label: "Metrics - conversations"
  }

  dimension: conversations_internal {
    type: number
    sql: ${TABLE}."CONVERSATIONS_INTERNAL" ;;
    group_label: "Dimensions - conversations"
  }

  measure: sum_conversations_internal {
    type: sum
    sql:  ${conversations_internal} ;;
    group_label: "Metrics - conversations"
  }

  dimension: conversations_outbound {
    type: number
    sql: ${TABLE}."CONVERSATIONS_OUTBOUND" ;;
    group_label: "Dimensions - conversations"
  }

  measure: sum_conversations_outbound {
    type: sum
    sql:  ${conversations_outbound} ;;
    group_label: "Metrics - conversations"
  }

  dimension: conversations_total {
    type: number
    sql: ${TABLE}."CONVERSATIONS_TOTAL" ;;
    group_label: "Dimensions - conversations"
  }

  measure: sum_conversations_total {
    type: sum
    sql:  ${conversations_total} ;;
    group_label: "Metrics - conversations"
  }

  dimension: conversations_with_replies {
    type: number
    sql: ${TABLE}."CONVERSATIONS_WITH_REPLIES" ;;
    group_label: "Dimensions - conversations"
  }

  measure: sum_conversations_with_replies {
    type: sum
    sql:  ${conversations_with_replies} ;;
    group_label: "Metrics - conversations"
  }

  ##### % of messages
  dimension: _pct_messages_replied_to_in_under_02_h_00_m {
    type: number
    sql: ${TABLE}."_OF_MESSAGES_REPLIED_TO_IN_UNDER_02_H_00_M" ;;
    group_label: "Dimensions - % replied in"
  }

  dimension: _pct_messages_replied_to_in_under_04_h_00_m {
    type: number
    sql: ${TABLE}."_OF_MESSAGES_REPLIED_TO_IN_UNDER_04_H_00_M" ;;
    group_label: "Dimensions - % replied in"
  }

  dimension: _pct_messages_replied_to_in_under_08_h_00_m {
    type: number
    sql: ${TABLE}."_OF_MESSAGES_REPLIED_TO_IN_UNDER_08_H_00_M" ;;
    group_label: "Dimensions - % replied in"
  }

  dimension: _pct_messages_replied_to_in_under_16_h_00_m {
    type: number
    sql: ${TABLE}."_OF_MESSAGES_REPLIED_TO_IN_UNDER_16_H_00_M" ;;
    group_label: "Dimensions - % replied in"
  }

  ##### AVG reply time
  dimension: dim_avg_first_reply_time_no_business_hours {
    type: number
    sql: ${TABLE}."AVG_FIRST_REPLY_TIME_NO_BUSINESS_HOURS_SECONDS" ;;
    value_format: "hh:mm:ss"
    group_label: "Dimensions - reply time"
  }

  measure: avg_first_reply_time_no_business_hours {
    type: number
    sql: (sum(${dim_avg_first_reply_time_no_business_hours}*${emails_received_first}) / sum(${emails_received_first}))/86400.0 ;;
    value_format: "hh:mm:ss"
    group_label: "Metrics - reply time"
  }

  dimension: dim_avg_first_reply_time_with_business_hours_seconds {
    type: number
    sql: ${TABLE}."AVG_FIRST_REPLY_TIME_WITH_BUSINESS_HOURS_SECONDS" ;;
    group_label: "Dimensions - reply time"
  }

  measure: avg_first_reply_time_with_business_hours {
    type: number
    sql: (sum(${dim_avg_first_reply_time_with_business_hours_seconds}*${emails_received_first}) / sum(${emails_received_first}))/86400.0 ;;
    value_format: "hh:mm:ss"
    group_label: "Metrics - reply time"
  }

  dimension: dim_avg_overall_reply_time_no_business_hours_seconds {
    type: number
    sql: ${TABLE}."AVG_OVERALL_REPLY_TIME_NO_BUSINESS_HOURS_SECONDS" ;;
    group_label: "Dimensions - reply time"
  }

  measure: avg_overall_reply_time_no_business_hours {
    type: number
    sql: (sum(${dim_avg_overall_reply_time_no_business_hours_seconds}*${emails_received_total}) / sum(${emails_received_total}))/86400.0 ;;
    value_format: "hh:mm:ss"
    group_label: "Metrics - reply time"
  }

  dimension: dim_avg_overall_reply_time_with_business_hours_seconds {
    type: number
    sql: ${TABLE}."AVG_OVERALL_REPLY_TIME_WITH_BUSINESS_HOURS_SECONDS" ;;
    group_label: "Dimensions - reply time"
  }

  measure: avg_overall_reply_time_with_business_hours {
    type: number
    sql: (sum(${dim_avg_overall_reply_time_with_business_hours_seconds}*${emails_received_total}) / sum(${emails_received_total}))/86400.0 ;;
    value_format: "hh:mm:ss"
    group_label: "Metrics - reply time"
    link: {label: "Average Response by CSM"      url: "{{ avg_response_by_csm._link }}&sorts=time_to_reply.avg_overall_reply_time_with_business_hours+desc"}
  }

  measure: avg_response_by_csm {
    drill_fields: [salesforce_users.user_name, email_address_clean, sum_emails_received_total, avg_overall_reply_time_with_business_hours]
    hidden:yes
    sql: 1=1 ;;
  }

  dimension: dim_avg_time_to_forward_no_business_hours_seconds {
    type: number
    sql: ${TABLE}."AVG_TIME_TO_FORWARD_NO_BUSINESS_HOURS_SECONDS" ;;
    group_label: "Dimensions - reply time"
  }

  measure: avg_time_to_forward_no_business_hours {
    type: number
    sql: (sum(${dim_avg_time_to_forward_no_business_hours_seconds}*${emails_sent_forwards}) / sum(${emails_sent_forwards}))/86400.0 ;;
    value_format: "hh:mm:ss"
    group_label: "Metrics - reply time"
  }

  dimension: dim_avg_time_to_forward_with_business_hours_seconds {
    type: number
    sql: ${TABLE}."AVG_TIME_TO_FORWARD_WITH_BUSINESS_HOURS_SECONDS" ;;
    group_label: "Dimensions - reply time"
  }

  measure: avg_time_to_forward_with_business_hours {
    type: number
    sql: (sum(${dim_avg_time_to_forward_with_business_hours_seconds}*${emails_sent_forwards}) / sum(${emails_sent_forwards}))/86400.0 ;;
    value_format: "hh:mm:ss"
    group_label: "Metrics - reply time"
  }

}

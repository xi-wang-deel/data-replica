view: chatloads_payments_peruser {
  derived_table: {
    sql: select * from dbt_zendesk_support.zd_payments_chatload_peruser
      ;;
  }

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  dimension_group: month {
    type: time
    sql: ${TABLE}."MONTH" ;;
  }

  dimension: active_users {
    type: number
    sql: ${TABLE}."ACTIVE_USERS" ;;
  }

  dimension: total_conversations {
    type: number
    sql: ${TABLE}."TOTAL_CONVERSATIONS" ;;
  }

  dimension: payment_chat_load_per_user {
    type: number
    sql: ${TABLE}."PAYMENT_CHAT_LOAD_PER_USER" ;;
  }

  set: detail {
    fields: [month_time, active_users, total_conversations, payment_chat_load_per_user]
  }
}

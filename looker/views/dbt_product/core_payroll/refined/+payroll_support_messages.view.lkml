include: "/looker/views/dbt_product/core_payroll/base/*"
view: +payroll_support_messages {

set: support_message_set {
  fields: [payroll_support_request_message_id, payroll_support_request_id, payroll_step, request_created_date,
    request_closed_date, hours_to_close_request]
}

  measure: count_payroll_versions {
    type: count_distinct
    group_label: "Counts"
    sql: ${payroll_event_version} ;;
    drill_fields: [support_message_set*]
  }

  measure: count_payroll_events {
    type: count_distinct
    group_label: "Counts"
    sql: ${payroll_event_id} ;;
    drill_fields: [support_message_set*]
  }

  measure: count_payroll_requests {
    type: count_distinct
    group_label: "Counts"
    sql: ${payroll_support_request_id} ;;
    drill_fields: [support_message_set*]
  }

  measure: count_payroll_support_messages {
    type: count_distinct
    group_label: "Counts"
    sql: ${payroll_support_request_message_id} ;;
    drill_fields: [support_message_set*]
  }

  measure: count_distinct_entities {
    type: count_distinct
    hidden: yes
    sql: ${legal_entity_id} ;;
    drill_fields: [support_message_set*]
  }

  measure: avg_hours_to_close_request {
    type: average
    sql: ${hours_to_close_request} ;;
    drill_fields: [support_message_set*]
    group_label: "Averages"
    description: "Average hours to close payroll support request, time from issue created to issue closed"
  }

  measure: avg_requests_per_payroll_version {
    type: number
    sql:  ${count_payroll_requests} / nullifzero(${count_payroll_versions}) ;;
    drill_fields: [support_message_set*]
    group_label: "Averages"
    description: "Average number of requests per Payroll version"
  }

  measure: avg_messages_per_request {
    type: number
    sql: ${count_payroll_support_messages} / nullifzero(${count_payroll_requests}) ;;
    drill_fields: [support_message_set*]
    group_label: "Averages"
    description: "Average number of messages per Payroll Support Request"
  }

  measure: avg_requests_per_entity {
    type: number
    sql: ${count_payroll_requests} / nullifzero(${count_distinct_entities}) ;;
    drill_fields: [support_message_set*]
    group_label: "Averages"
    description: "Average Payroll Support Requests per Legal Entity"
  }

  measure: avg_requests_per_payroll_event {
    type: number
    sql: ${count_payroll_requests} / nullifzero(${count_payroll_events}) ;;
    drill_fields: [support_message_set*]
    group_label: "Averages"
    description: "Average Payroll Support Requests per Payroll Event"
  }

  }

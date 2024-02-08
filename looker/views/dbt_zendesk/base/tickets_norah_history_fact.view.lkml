#view: tickets_norah_history_fact {
#    view_label: "Tickets Norah History Fact"
#    sql_table_name: dbt_zendesk_support.zendesk_support_deel__tickets_norah_history_fact ;;
#
#
######## DIMENSIONS ###########
#
#
#dimension: ticket_id {
#  type: number
#  sql: ${TABLE}.ticket_id ;;
#  hidden: yes
#  primary_key: yes
#}
#
#
#  dimension_group: first_sent_to_norah {
#    type: time
#    datatype: timestamp
#    timeframes: [
#      raw,
#      time,
#      date,
#      week,
#      month,
#      quarter,
#      year
#    ]
#    sql: ${TABLE}.first_sent_to_norah ;;
#  }
#
#  dimension_group: initially_assigned {
#    type: time
#    timeframes: [
#      raw,
#      time,
#      date,
#      week,
#      month,
#      quarter,
#      year
#    ]
#    sql: ${TABLE}.initially_assigned ;;
#  }
#
#  dimension_group: first_response {
#    type: time
#    timeframes: [
#      raw,
#      time,
#      date,
#      week,
#      month,
#      quarter,
#      year
#    ]
#    sql: ${TABLE}.first_response ;;
#  }
#
#
#
#dimension_group: first_updated_status {
#  type: time
#  datatype: timestamp
#  timeframes: [
#    raw,
#    time,
#    date,
#    week,
#    month,
#    quarter,
#    year
#  ]
#  sql: ${TABLE}.first_updated_status ;;
#}
#
#
#dimension_group: first_solved {
#  type: time
#  datatype: timestamp
#  timeframes: [
#    raw,
#    time,
#    date,
#    week,
#    month,
#    quarter,
#    year
#  ]
#  sql:${TABLE}.first_solved ;;
#}
#
#  dimension_group: last_solved {
#    type: time
#    datatype: timestamp
#    timeframes: [
#      raw,
#      time,
#      date,
#      week,
#      month,
#      quarter,
#      year
#    ]
#    sql:${TABLE}.last_solved ;;
#  }
#
#  dimension_group: first_closed {
#    type: time
#    datatype: timestamp
#    timeframes: [
#      raw,
#      time,
#      date,
#      week,
#      month,
#      quarter,
#      year
#    ]
#    sql:${TABLE}.first_closed ;;
#  }
#
#
#  dimension_group: max_closed {
#    type: time
#    datatype: timestamp
#    timeframes: [
#      raw,
#      time,
#      date,
#      week,
#      month,
#      quarter,
#      year
#    ]
#    sql:${TABLE}.max_closed ;;
#  }
#
#dimension_group: first_solved_or_closed {
#  type: time
#  datatype: timestamp
#  timeframes: [
#    raw,
#    time,
#    date,
#    week,
#    month,
#    quarter,
#    year
#  ]
#  sql:${TABLE}.first_solved_or_closed ;;
#}
#
#dimension_group: first_solved_by_cx {
#  type: time
#  datatype: timestamp
#  timeframes: [
#    raw,
#    time,
#    date,
#    week,
#    month,
#    quarter,
#    year
#  ]
#  sql:${TABLE}.first_solved_by_cx ;;
#}
#
#dimension_group: last_solved_by_cx {
#  type: time
#  datatype: timestamp
#  timeframes: [
#    raw,
#    time,
#    date,
#    week,
#    month,
#    quarter,
#    year
#  ]
#  sql:${TABLE}.last_solved_by_cx ;;
#}
#
#
#
########### Measures #######
#
#
#
#
#}

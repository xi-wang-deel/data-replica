view: tickets_chats_comments {
  sql_table_name: dbt_zendesk_support.zd_tickets_chats_comments ;;

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}.ticket_id ;;
    link: {
      label: "Zendesk Ticket Lookup"
      url: "/dashboards/zendesk::ticket_lookup?Ticket={{ value }}"
      icon_url: "http://www.looker.com/favicon.ico"
    }
  }


  dimension_group: chats_created_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week,
      day_of_month,
      month_name
    ]
    sql: ${TABLE}.chats_in_timestamp ;;
  }

  dimension: total_agents_chatting {
    type: string
    sql: ${TABLE}.count_distinct_agents_chatting ;;
  }

  measure: count_agents_chatting {
    type: sum
    sql: ${total_agents_chatting};;
  }

}

view: tickets_chats {

    sql_table_name: dbt_zendesk_support.zd_tickets_chats ;;


 ######## DIMENSIONS ########



    dimension: ticket_id {
      type: number
      #hidden: yes
      primary_key: yes
      sql: ${TABLE}.ticket_id ;;
      link: {
        label: "Zendesk Ticket Lookup"
        url: "/dashboards/zendesk::ticket_lookup?Ticket={{ value }}"
        icon_url: "http://www.looker.com/favicon.ico"
      }
    }

  dimension: ticket_id_link {
    type: number
    sql: ${TABLE}.ticket_id;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }}</a> ;;
    link: {
      label: "Zendesk Ticket"
      url: "https://letsdeel.zendesk.com/agent/tickets/{{ value }}"
      icon_url: "https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico"
    }
  }

  dimension: conversation_id {
    hidden: yes
    sql: ${TABLE}.conversation_id ;;
  }

    dimension_group: time_chat_first_response {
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
      sql: ${TABLE}.chat_first_response ;;
      description: "Timestamp for Agent First Response in chat"
    }



  dimension_group: conversation_created_at {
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
    sql: ${TABLE}.conversation_start ;;
  }

  dimension_group: conversation_ended_at {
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
    sql: ${TABLE}.conversation_end ;;
  }

  dimension: agent{
    type: string
    sql: ${TABLE}.assigned_agent ;;
  }

  dimension: conversation_lenght_in_seconds {
    hidden:  yes
    sql: ${TABLE}.conversation_lenght ;;
  }

  dimension: agent_messages_count{
    type: number
    sql: ${TABLE}.agent_messages_count ;;
  }


 ######## CUSTOM DIMENSIONS ########

  dimension: conversation_length_in_minutes{
    type: number
    value_format: "0.00"
    sql: 1.00 * TIMESTAMPDIFF(minute,${conversation_created_at_raw}, ${conversation_ended_at_raw}) ;;
  }


  dimension: conversation_length_in_minutes_seconds {
    type: number
    hidden: yes
    value_format: "mm:ss"
    sql: 1.00 * TIMESTAMPDIFF(seconds,${conversation_created_at_raw}, ${conversation_ended_at_raw})/ 86400.0 ;;
  }

 ######## MEASURES ########

  measure: count_conversations {
    type: count
    drill_fields: [conversations_detail*]
  }

  measure: count_distinct_agents {
    type: count_distinct
    sql: ${agent};;
    drill_fields: [agent_detail*]
  }

  measure: count_distinct_chats {
    type: count_distinct
    sql: ${ticket_id};;
    drill_fields: [detail*]
  }

  measure: avg_handle_time {
    type: average
    sql: ${conversation_length_in_minutes} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
  }

  measure: avg_agent_replies_to_close {
    type: average
    sql: ${agent_messages_count} ;;
    value_format_name: decimal_2
    drill_fields: [conversations_detail*]
  }

  measure: count_time_handling_higher_30_min {
    hidden: yes
    type: count_distinct
    sql: case when ${conversation_length_in_minutes} > 30 then ${ticket_id} end ;;
  }

  measure: percentage_handle_time_higher_30_minutes {
    type: number
    value_format: "0.0%"
    sql: ${count_time_handling_higher_30_min}* 1.0 /NULLIF(${count_conversations},0) ;;
    drill_fields: [tickets.ticket_link, conversation_created_at_date, count_time_handling_higher_30_min, agent, tickets.subject]
  }

  set: detail {
    fields: [tickets.ticket_link, tickets.created_date, tickets.status, requester.name, tickets.subject]
  }

  set: agent_detail {
    fields: [ agent]
  }

  set: conversations_detail {
    fields: [ agent, tickets.ticket_link, count_conversations, avg_agent_replies_to_close]
  }


  }

view: tickets_chats {

    sql_table_name: dbt_zendesk_support.zd_tickets_chats ;;

    dimension: ticket_id {
      hidden: yes
      primary_key: yes
      sql: ${TABLE}.ticket_id ;;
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


  }

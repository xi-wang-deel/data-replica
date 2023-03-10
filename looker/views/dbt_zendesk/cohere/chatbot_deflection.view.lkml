view: chatbot_deflection {
    sql_table_name: dbt_cohere.heap_cohere_deel__chatbot_deflection ;;

    dimension: session_id {
      primary_key: yes
      type: string
      sql: ${TABLE}._session_id ;;
    }

  dimension: cohere_session_id {
    type: string
    sql: ${TABLE}._session_id  ;;
    html: <a href="http://app.cohere.io/chats/{{ value }}" target="_blank"><img src="https://t1.gstatic.com/faviconV2?client=SOCIAL&type=FAVICON&fallback_opts=TYPE,SIZE,URL&url=https://www.cohere.ai" height=16 width=16> {{ value }}</a> ;;
    label: "Cohere Session ID"
  }

    dimension_group: created {
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        hour_of_day,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.created_at ;;
    }

  dimension: enduser_profile_type {
    type: string
    sql: ${TABLE}.enduser_profile_type ;;
  }

  dimension: workflow_name {
    type: string
    sql: ${TABLE}.workflow_name ;;
  }

  dimension: root_cause {
    type: string
    sql: ${TABLE}.root_cause ;;
  }

  dimension: agent_email {
    type: string
    sql: ${TABLE}.agent_email ;;
  }

  dimension: agent_pod {
    type: string
    sql: ${TABLE}.agent_pod ;;
  }

  dimension: enduser_email {
    type: string
    sql: ${TABLE}.user_email ;;
  }

    dimension: domain {
      type: string
      sql: ${TABLE}.domain ;;
    }

    dimension: is_deflected {
      type: yesno
      sql: ${TABLE}.is_deflected ;;
    }

    dimension: zendesk_ticket_id {
      type: number
      hidden: yes
      sql: ${TABLE}.zendesk_ticket_id ;;
    }

  dimension: zendesk_ticket_link {
    hidden: no
    type: string
    sql: ${TABLE}.zendesk_ticket_id ;;
    html: <img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }} ;;
    link: {
      label: "Zendesk Ticket"
      url: "https://letsdeel.zendesk.com/agent/tickets/{{ value }}"
      icon_url: "https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico"
    }
  }

  ################ MEASURES ####################

  measure: count_deflected {
    label: "Count Deflected"
    type: count_distinct
    filters: {
      field: is_deflected
      value: "Yes"
    }
    sql: ${session_id};;
    drill_fields: [detail*]
    description: "Count chatbot interactions that were self served"
  }

  measure: count_not_deflected {
    label: "Count Not Deflected"
    type: count_distinct
    filters: {
      field: is_deflected
      value: "No"
    }
    sql: ${session_id};;
    drill_fields: [detail*]
    description: "Count chatbot interactions that finished in an agent interaction"
  }

  measure: count {
    label: "Count"
     type: count
     drill_fields: [detail*]
   }

  measure: deflection_rate {
    label: "Deflection Rate"
    type: number
    value_format: "0.00\%"
    sql: ${count_deflected} /nullif(${count},0) * 100 ;;
    drill_fields: [detail*]
    description: "Chatbot Self Served Over Total Interactions"
  }


#######################


  # ----- Sets of fields for drilling ------
  set: detail {
    fields: [
      cohere_session_id,
      created_date,
      enduser_profile_type,
      enduser_email,
      workflow_name,
      root_cause,
      domain,
      is_deflected,
      zendesk_ticket_link
    ]
  }



  ############ Parameters #####################

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_ticket_created {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${created_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${created_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${created_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${created_quarter}
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - created_at."
  }


}

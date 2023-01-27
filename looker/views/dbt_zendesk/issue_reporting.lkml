view: zendesk_issue_reporting {
    sql_table_name: dbt_zendesk_support.issue_reporting;;

    dimension: id {
      type: number
      hidden:  yes
      primary_key: yes
      sql: ${TABLE}.id_row  ;;
      description: "PK"
    }


    dimension_group: created_at{
      type: time
      timeframes: [
        date,
      ]
      sql: ${TABLE}.created_date ;;
    }

    dimension: reporter {
      type: string
      sql: ${TABLE}.reporter  ;;
    }

    dimension: issue {
      type: string
      sql: ${TABLE}.issue  ;;
    }

    dimension: description {
      type: string
      #hidden:yes
      sql: ${TABLE}.description  ;;
    }

    dimension: current_shift_manager {
      type: string
      sql: ${TABLE}.current_shift_manager  ;;
    }

    dimension: priority {
      type: string
      sql: ${TABLE}.priority  ;;
    }

    dimension: zendesk_links {
      type: string
      #hidden: yes
      sql: ${TABLE}.zendesk_links  ;;
    }

    dimension: zd_ticket_link {
      type: number
      sql: ${TABLE}.zendesk_ticket_link ;;
      html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }}</a> ;;
    }

    dimension: amount_of_users_affected {
      type: string
      sql: ${TABLE}.amount_of_users_affected  ;;
    }


#############   MEASURES ##########

    measure: count {
      type: count
      drill_fields: [detail*]
    }


    set: detail {
      fields: [created_at_date, reporter, issue, description, current_shift_manager, priority,amount_of_users_affected, zendesk_links, zd_ticket_link]
    }

  }
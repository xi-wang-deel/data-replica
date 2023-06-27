view: zendesk_support_deel__country_tickets {
    sql_table_name: "DBT_ZENDESK_SUPPORT"."ZENDESK_SUPPORT_DEEL__COUNTRY_TICKETS"
      ;;

    dimension: avg_monthly_eor_contracts_w_benefits {
      type: number
      sql: ${TABLE}."AVG_MONTHLY_EOR_CONTRACTS_W_BENEFITS" ;;
    }

    dimension: country_ticket_id {
      type: string
      primary_key: yes
      sql: ${TABLE}."COUNTRY_TICKET_ID" ;;
    }

    dimension_group: month {
      type: time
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
      sql: ${TABLE}."MONTH" ;;
    }

    dimension: support_tickets_per_contract {
      type: number
      sql: ${TABLE}."SUPPORT_TICKETS_PER_CONTRACT" ;;
    }

    dimension: tickets {
      type: number
      sql: ${TABLE}."TICKETS" ;;
    }

    dimension: zendesk_employee_country {
      type: string
      sql: ${TABLE}."ZENDESK_EMPLOYEE_COUNTRY" ;;
    }


    measure: pct_monthly_eor_contracts_w_benefit {
      type: average
      value_format_name: "percent_2"
      sql: ${avg_monthly_eor_contracts_w_benefits} ;;
      drill_fields: [drill_for_bens*]
    }

    measure: avg_tickets_per_contract {
      type: average
      sql: ${support_tickets_per_contract} ;;
      drill_fields: [drill_for_bens*]
    }

    measure: count_tickets {
      type: sum
      sql: ${tickets} ;;
      drill_fields: [drill_for_bens*]
    }

    set: drill_for_bens {
      fields: [month_date, zendesk_employee_country, tickets, support_tickets_per_contract, avg_monthly_eor_contracts_w_benefits]
    }
  }

view: zendesk_support_deel__country_tickets {
    sql_table_name: "DBT_ZENDESK_SUPPORT"."ZENDESK_SUPPORT_DEEL__COUNTRY_TICKETS"
      ;;


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ELIJAH_EVANS' ;;
## Created date:12/14/23;;
## Updated date:12/14/24;;
## Description:' 'Country Tickets Base Model;;


#}

##################
#---DIMENSIONS---#
##################

#{

    dimension: avg_monthly_eor_contracts_w_benefits {
      type: number
      description: "The average number of eor contracts in that month that had benefits. It's an average because the value can fluctuate daily throughout a month"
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
      description: "Average number of support tickets per contract"
      sql: ${TABLE}."SUPPORT_TICKETS_PER_CONTRACT" ;;
    }

    dimension: total_tickets {
      type: number
      description: "Total benefits related Zendesk tickets"
      sql: ${TABLE}."TOTAL_TICKETS" ;;
    }

    dimension: l1_pension_tickets {
      type: number
      description: "Total L1 Pension Zendesk tickets"
      sql: ${TABLE}."COUNT_L1_PENSION_TICKETS" ;;
    }

    dimension: l2_pension_tickets {
      type: number
      description: "Total L2 Pension Zendesk tickets"
      sql: ${TABLE}."COUNT_L2_PENSION_TICKETS" ;;
    }

    dimension: l1_health_tickets {
      type: number
      description: "Total L1 Health Benefits Zendesk tickets"
      sql: ${TABLE}."COUNT_L1_HEALTH_TICKETS" ;;
    }

    dimension: l2_health_tickets {
      type: number
      description: "Total L2 Health Benefits Zendesk tickets"
      sql: ${TABLE}."COUNT_L2_HEALTH_TICKETS" ;;
    }

    dimension: zendesk_employee_country {
      type: string
      description: "Employee Country via Zendesk custom employee country field"
      sql: ${TABLE}."ZENDESK_EMPLOYEE_COUNTRY" ;;
    }

#}


  }

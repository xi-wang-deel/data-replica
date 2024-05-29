include: "/looker/views/dbt_mobility/base/rpt_mobility_invoicing_by_type.view.lkml"
view: +rpt_mobility_invoicing_by_type {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [invoice_id,
      quote_id,
      related_ticket_type,
      invoice_issued_date]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: invoice_is_on_platform {
    type: yesno
    sql: ${TABLE}."RELATED_TICKET_TYPE" in ('VISA_IMMIGRATION_ASSESSMENT', 'WORK_AUTHORIZATION_VERIFICATION', 'VISA_APPLICATION');;
    description: "Is the ticket invoiced though Mobility Teams Products"
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: total_revenue {
    type: sum
    sql: ${mobility_revenue_usd} ;;
    drill_fields: [detail*]
    description: "Total revenue from all mobility revenue types"
  }

  measure: number_off_platform_tickets {
    type: count_distinct
    sql: case
          when ${related_ticket_type} = 'process off-platform' then ${invoice_id}
    end;;
    drill_fields: [detail*]
    description: "Number of Tickets invoiced Off Platform"
  }

  measure: number_on_platform_tickets {
    type: count_distinct
    sql: case
          when ${related_ticket_type} in ('VISA_IMMIGRATION_ASSESSMENT', 'WORK_AUTHORIZATION_VERIFICATION') then ${invoice_id}
    end;;
    drill_fields: [detail*]
    description: "Number of Tickets invoiced using the Mobility Team Products"
  }

  measure: total_revenue_off_platform_tickets {
    type: sum
    sql: case
          when ${related_ticket_type} = 'process off-platform' then ${mobility_revenue_usd}
    end;;
    drill_fields: [detail*]
    description: "Total revenue accrued using off platform invoicing"
  }

  measure: total_revenue_on_platform_tickets {
    type: sum
    sql: case
          when ${related_ticket_type} in ('VISA_IMMIGRATION_ASSESSMENT', 'WORK_AUTHORIZATION_VERIFICATION') then ${mobility_revenue_usd}
    end;;
    drill_fields: [detail*]
    description: "Number of Tickets invoiced using the Mobility Team Products"
  }

  }

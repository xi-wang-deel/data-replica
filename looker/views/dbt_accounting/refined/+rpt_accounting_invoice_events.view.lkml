include: "/looker/views/dbt_accounting/base/rpt_accounting_invoice_events.view.lkml"
view: +rpt_accounting_invoice_events {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date:10/25/24;;
## Updated date:10/25/24;;


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
      invoice_event_id,
      is_processed,
      issued_at_date,
      paid_at_date
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{


#}

#################
#--- MEASURES ---#
#################

#{
  measure: total_invoice_events {
    type: count_distinct
    sql: ${invoice_event_id} ;;
    value_format_name: decimal_0
    description: "Count of invoice events"
    drill_fields: [detail*]
  }

  measure: total_migrated_invoice_events {
    type: count_distinct
    filters: [is_processed: "true"]
    sql: ${invoice_event_id} ;;
    value_format_name: decimal_0
    description: "Count of invoices migrated (is_processed = true)"
    drill_fields: [detail*]
  }

  measure: perc_migrated_invoice_events {
    type: number
    sql: ${total_migrated_invoice_events} / ${total_invoice_events} ;;
    value_format_name: percent_1
    description: "% of migrated invoice events"
    drill_fields: [detail*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

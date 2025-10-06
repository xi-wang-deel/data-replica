view: rpt_accounting_invoice_events {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_accounting.rpt_accounting_invoice_events
   -- if prod -- analytics.rpt_accounting.rpt_accounting_invoice_events
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:01/13/25;;
## Updated date:01/13/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: invoice_event_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.invoice_event_id ;;
    description: "PK of this table"
  }

  dimension: is_processed {
    type: yesno
    sql: ${TABLE}.is_processed ;;
    description: "If status of invoice event != 'WAITING', we classify this as processed by the automation process."
  }

  dimension_group: paid_at {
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
    sql: ${TABLE}.paid_at ;;
    description: "Timestamp when the invoice record was created"
  }

  dimension_group: issued_at {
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
    sql: ${TABLE}.issued_at ;;
    description: "Timestamp when the invoice was issued"
  }

#}

}

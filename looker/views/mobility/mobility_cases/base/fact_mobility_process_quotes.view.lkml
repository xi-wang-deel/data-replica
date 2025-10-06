view: fact_mobility_process_quotes {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_process_quotes
   -- if prod -- analytics.mobility.fact_mobility_process_quotes
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:04/02/24;;
## Updated date:04/02/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: quote_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.quote_id ;;
    description: "Unique ID for the record"
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}.invoice_id ;;
    description: "Unique ID for the records invoice"
  }

  dimension: created_by {
    type: number
    sql: ${TABLE}.created_by ;;
    description: "Unique ID for the records creator"
  }

  dimension: quote_creation_agent {
    type: string
    sql: ${TABLE}.quote_creation_agent ;;
    description: "Name of the agent that created the quote"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "current status of the quote according to quote status table"
  }

  dimension: is_processed {
    type: yesno
    sql: ${TABLE}.is_processed ;;
    description: "Boolean for has the quote been processed"
  }

  dimension: is_invoice_paid {
    type: yesno
    sql: ${TABLE}.is_invoice_paid ;;
    description: "Boolean for the invoice being paid"
  }

  dimension: is_approved {
    type: yesno
    sql: ${TABLE}.is_approved ;;
    description: "Boolean for the quote being approved"
  }

  dimension: invoice_amount {
    type: number
    sql: ${TABLE}.invoice_amount ;;
    description: "Amount invoiced for the quote"
  }

  dimension: invoice_amount_usd {
    type: number
    sql: ${TABLE}.invoice_amount_usd ;;
    description: "Amount invoiced for the quote in USD"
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
    description: "timestamp when client paid"
  }

  dimension_group: approved_at {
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
    sql: ${TABLE}.approved_at ;;
    description: "timestamp when client approved the quote"
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "Unique ID for the record"
  }

  dimension_group: processed_at {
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
    sql: ${TABLE}.processed_at ;;
    description: "date when the invoice was processed, it can happen when the invoice is paid or before Deel receives the funds if it is trusted to receive the money later on. The invoice processing step means that any business logic to release the invoice goods is triggered, it usually means allowing releasing the invoice funds when the invoice is due regardless of client payment status"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when the invoice record was created"
  }

  dimension: minutes_in_pending_approval {
    type: number
    sql: ${TABLE}.minutes_in_pending_approval ;;
    description: "how many minutes has the invoice spent in pending approval status"
  }

  dimension: minutes_in_awaiting_payment {
    type: number
    sql: ${TABLE}.minutes_in_awaiting_payment ;;
    description: "how many minutes has the invoice spent in awaiting payment status"
  }

  dimension: minutes_in_rejected {
    type: number
    sql: ${TABLE}.minutes_in_rejected ;;
    description: "how many minutes has the invoice spent in rejected status"
  }

  dimension: minutes_to_pay {
    type: number
    sql: ${TABLE}.minutes_to_pay ;;
    description: "how many minutes it took the client to pay the invoice since creation"
  }

  dimension: minutes_to_process {
    type: number
    sql: ${TABLE}.minutes_to_process ;;
    description: "how many minutes it took for the quote to be processed"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}

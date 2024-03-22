view: deel_mobility_quotes {
    sql_table_name:
    -- if dev -- dev_analytics.dbt_mobility.deel_mobility_quotes
    -- if prod -- analytics.dbt_mobility.deel_mobility_quotes
    ;;

  dimension: quote_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."QUOTE_ID" ;;
  }

  dimension: related_ticket_id {
    type: string
    sql: ${TABLE}."RELATED_TICKET_ID" ;;
    description: "WAV, VIA or Application ID for this quote"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension_group: created {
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: quote_processed {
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
    sql: ${TABLE}."QUOTE_PROCESSED_AT" ;;
  }

  dimension_group: quote_accepted {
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
    sql: ${TABLE}."QUOTE_ACCEPTED_AT" ;;
  }

  dimension_group: updated {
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension_group: invoice_issued {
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
    sql: ${TABLE}."INVOICE_ISSUED_AT" ;;
  }

  dimension_group: invoice_paid {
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
    sql: ${TABLE}."INVOICE_PAID_AT" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: note {
    type: string
    sql: ${TABLE}."NOTE" ;;
  }

  dimension: process_type {
    type: string
    sql: ${TABLE}."PROCESS_TYPE" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: ticket_status_on_creation {
    type: string
    sql: ${TABLE}."RELATED_TICKET_STATUS_ON_QUOTE_CREATION" ;;
  }

  dimension: related_ticket_type {
    type: string
    sql: ${TABLE}."RELATED_TICKET_TYPE" ;;
    description: "Whether the ticket is VIA, WAV or Application"
  }

  dimension: monthly_fee {
    type: number
    sql: ${TABLE}."MONTHLY_FEE" ;;
  }

  dimension: is_quote_accepted {
    type: yesno
    sql: case when ${TABLE}."QUOTE_ACCEPTED_AT" is null then false
          else true
    end ;;
    description: "Whether the quote was accepted or not"
  }

  dimension: is_invoice_paid {
    type: yesno
    sql: ${TABLE}."IS_INVOICE_PAID" ;;
    description: "Whether the invoice was paid or not"
  }

  dimension: is_invoice_issued {
    type: yesno
    sql: ${TABLE}."IS_INVOICE_ISSUED" ;;
    description: "Whether the invoice was issued or not"
  }

####### MEASURES #######

  measure: count {
    type: count
    drill_fields: [quote_drill*]
  }

  measure: sum_fee {
    type: sum
    sql: ${monthly_fee} ;;
  drill_fields: [quote_drill*]
  label: "Total Fee from Quotes"
}

############### SETS #########################

set: quote_drill {
  fields: [quote_id, contract_oid, status, monthly_fee ]
}
}

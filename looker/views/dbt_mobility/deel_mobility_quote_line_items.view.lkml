view: deel_mobility_quote_line_items {
  sql_table_name: "DBT_MOBILITY"."DEEL_MOBILITY_QUOTE_LINE_ITEMS"
    ;;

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

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: invoice_id {
    type: string
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: quote_id {
    type: string
    sql: ${TABLE}."QUOTE_ID" ;;
  }

  dimension: quote_item_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."QUOTE_ITEM_ID" ;;
  }

  dimension: report_type {
    type: string
    sql: ${TABLE}."REPORT_TYPE" ;;
  }

  dimension: local_amount {
    type: string
    sql: ${TABLE}."LOCAL_AMOUNT" ;;
  }

  dimension: amount_usd {
    type: string
    sql: ${TABLE}."AMOUNT_USD" ;;
  }

  dimension: transaction_currency {
    type: string
    sql: ${TABLE}."TRANSACTION_CURRENCY" ;;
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

##### MEASURES #####

  measure: count {
    type: count
    drill_fields: [quote_line_drill*]
  }

  measure: sum_fees_local_currency {
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [quote_line_drill*]
    sql: ${local_amount} ;;
  }

   measure: sum_fees_usd {
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [quote_line_drill*]
    sql: ${amount_usd} ;;
  }

##### SETS #####

  set: quote_line_drill {
    fields: [quote_id, invoice_id, local_amount, transaction_currency, name]
  }
}

view: deel_mobility_quote_line_items {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_mobility.deel_mobility_quote_line_items
        -- if prod -- analytics.dbt_mobility.deel_mobility_quote_line_items
    ;;

  dimension: quote_item_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."QUOTE_ITEM_ID" ;;
  }

  dimension: quote_id {
    type: string
    sql: ${TABLE}."QUOTE_ID" ;;
  }

  dimension: invoice_id {
    type: string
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

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
    description: "Quote Line Item Category"
  }

  dimension: report_type {
    type: string
    sql: ${TABLE}."REPORT_TYPE" ;;
  }

  dimension: transaction_currency {
    type: string
    sql: ${TABLE}."TRANSACTION_CURRENCY" ;;
  }

  dimension: local_amount {
    type: string
    sql: ${TABLE}."LOCAL_AMOUNT" ;;
  }

  dimension: amount_usd {
    type: string
    sql: ${TABLE}."AMOUNT_USD" ;;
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
    description: "Total Fees in Local Currency"
  }

   measure: sum_fees_usd {
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [quote_line_drill*]
    sql: ${amount_usd} ;;
    description: "Total Fees in USD"
  }

##### SETS #####

  set: quote_line_drill {
    fields: [quote_id, invoice_id, local_amount, transaction_currency, name]
  }
}

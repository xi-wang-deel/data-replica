view: fact_invoice_sanity_checks {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_invoices.fact_invoice_sanity_checks
    -- if prod -- analytics.dbt_invoices.fact_invoice_sanity_checks
    ;;

  #########################
  #---    DIMENSIONS   ---#
  #########################

  dimension: sanity_check_id {
    primary_key: yes
    type: number
    description: "Invoice sanity check primary key."
    sql: ${TABLE}."SANITY_CHECK_ID" ;;
  }

  dimension_group: created_from {
    type: time
    description: "Minimum backend invoice creation timestamp."
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT_FROM" ;;
  }

  dimension_group: created_to {
    type: time
    description: "Maximum backend invoice creation timestamp."
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT_TO" ;;
  }

  dimension_group: ran {
    type: time
    description: "Date when sanity check was started."
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."RAN_AT" ;;
  }

  dimension: subset {
    type: string
    description: "Invoice sanity check subset"
    sql: ${TABLE}."SUBSET" ;;
  }

  #########################
  #---     MEASURES    ---#
  #########################

  measure: sanity_checks_count {
    type: count
  }

  measure: total_found_invoices_count {
    type:  sum
    description: "The number of backend invoices found in the check."
    sql: ${TABLE}."FOUND_INVOICE_COUNT";;
  }

  measure: total_mismatched_invoices_count {
    type:  sum
    description: "The number of data mismatches between Backend DB and Invoicing DB."
    sql: ${TABLE}."MISMATCH_COUNT";;
  }

  measure: total_compared_invoices_count {
    type:  sum
    description: "The number of backend/invoicing invoices compared in the check."
    sql: ${TABLE}."COMPARED_INVOICE_COUNT";;
  }

  measure: migrated_invoices_percentage {
    type: number
    description: "The share of compared invoives out of found invoices in the Backend DB"
    sql: ${total_compared_invoices_count}/${total_found_invoices_count} ;;
    value_format_name: percent_1
  }

  measure: mismatched_invoices_percentage {
    type: number
    description: "The share of mismatched invoices between Backend DB and Invoicing DB out of total compared invoives"
    sql: ${total_mismatched_invoices_count}/${total_compared_invoices_count} ;;
    value_format_name: percent_1
  }
}

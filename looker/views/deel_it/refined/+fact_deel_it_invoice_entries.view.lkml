include: "../base/fact_deel_it_invoice_entries.view.lkml"

view: +fact_deel_it_invoice_entries{
  ## Owner: 'Alcan' ;;
  ## Created date: 20250514 ;;
  ## Updated date: 20250514 ;;
  ## Description: 'Extended fact_deel_it_invoice_entries view' ;;

  ##################
  # ------SETS------#
  ##################

  #{

  #}

  ##################
  # ---PARAMETERS---#
  ##################

  #{
  # Add parameters as needed
  #}

  ##################
  # ---DIMENSIONS---#
  ##################

  #{
  # Add dimensions as needed
  #}

  ##################
  # ----MEASURES----#
  ##################

  #{
  measure: sum_price_amount {
    label: "Total Price Amount"
    description: "Used in conjunction with price currency to get total price amount of an invoice or invoice entry"
    type: sum
    sql: ${price_amount} ;;
    value_format: "#,##0.00"
  }

  measure: sum_revenue_usd {
    label: "Revenue USD"
    description: "Used to get the revenue amount from invoice lines. Is built to use the deferral logic by default"
    type: sum
    sql: ${revenue_usd} ;;
    value_format: "#,##0.00"
  }

  measure: count_invoices {
    label: "Count Invoices"
    description: "Count number of distinct invoices"
    type: count_distinct
    sql_distinct_key: ${invoice_id} ;;
    sql: ${invoice_id};;
    value_format: "#"
  }

  measure: count_invoice_entries {
    label: "Count Invoice Entries (no Deel deferral logic applied)"
    description: "Used to count distinct invoice entries but without the deferred fan out"
    type: count_distinct
    sql_distinct_key: ${id} ;;
    sql: {id} ;;
    value_format: "#"
  }

  measure: count_invoice_entries {
    label: "Count Invoice Entries ((no Deel deferral logic applied))"
    description: "Used to count distinct invoice entries but without the deferred fan out"
    type: count
    value_format: "#"
  }

  measure: count_organizations { 
    label: "Count of distinct organizations" 
    type: count_distinct
    sql_distinct_key: ${organization_id};;
    sql: ${organization_id};;
    value_format: "#"
  }

  #}
}

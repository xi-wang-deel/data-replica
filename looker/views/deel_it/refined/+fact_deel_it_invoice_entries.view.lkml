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

  #}
}

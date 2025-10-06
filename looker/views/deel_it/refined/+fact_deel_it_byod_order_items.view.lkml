include: "../base/fact_deel_it_byod_order_items.view.lkml"

view: +fact_deel_it_byod_order_items {
  ## Owner: 'Alcan' ;;
  ## Created date: 20250404 ;;
  ## Updated date: 20250404 ;;
  ## Description: 'Extended fact_deel_it_byod_order_items view' ;;

  ##################
  # ------SETS------#
  ##################

  #{
  # Add sets as needed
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
  measure: sum_expected_quantity {
    label: "Expected number of Items in order"
    type: sum
    sql: ${TABLE}.expected_quantity ;;
    description: "Sum of expected number of items in the order "
    value_format_name: decimal_0 
  }

  measure: sum_received_quantity {
    label: "Number of Items in order already received"
    type: sum
    sql: ${TABLE}.received_quantity ;;
    description: "Sum of number of items in the order that have been received "
    value_format_name: decimal_0 
  }

  measure: sum_outstanding_quantity {
    label: "Outstanding number of Items in order"
    type: sum
    sql: ${TABLE}.outstanding_quantity ;;
    description: "Sum of outstanding number of items in the order "
    value_format_name: decimal_0 
  }


  #}
}

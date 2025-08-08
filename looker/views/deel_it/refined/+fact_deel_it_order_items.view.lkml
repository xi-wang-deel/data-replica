include: "../base/fact_deel_it_order_items.view.lkml"

view: +fact_deel_it_order_items {
  ## Owner: 'PETE_OWLETT' ;;
  ## Created date: 20241024 ;;
  ## Updated date: 20241024 ;;
  ## Description: 'Extended fact_deel_it_orders view' ;;

  ##################
  # ------SETS------#
  ##################

  #{
    set: detail {
      fields: [order_id, is_approved, sku, to_country_name, warehouse_name, organization_id]
    }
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
    measure: count_orders {
      label: "Count Orders"
      type: count_distinct
      sql: {order_id} ;;
      drill_fields: [detail*]
    }
  #}
}

include: "../base/fact_deel_it_inventory_daily.view.lkml"

view: +fact_deel_it_inventory_daily {
  ## Owner: 'PETE_OWLETT' ;;
  ## Created date: 20241024 ;;
  ## Updated date: 20241024 ;;
  ## Description: 'Extended fact_deel_it_inventory_daily view' ;;

  ##################
  # ------SETS------#
  ##################

  #{
    set: detail {
      fields: [
        hofy_subsidiary_name,
        hofy_warehouse_type,
        location,
        new_vs_used,
        ownership,
        parent_product_category,
        product_brand_top_20,
        warehouse_country_code,
        warehouse_name
        ]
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
  measure: sum_initial_cost_amount_gbp {
    label: "Total Initial Cost Amount (GBP)"
    group_label: "Inventory Values"
    type: sum
    sql: ${initial_cost_amount_gbp} ;;
    drill_fields: [detail*]
    value_format_name: gbp
  }
  measure: sum_current_value_amount_gbp {
    label: "Total Current Value Amount (GBP)"
    group_label: "Inventory Values"
    type: sum
    sql: ${current_value_amount_gbp} ;;
    drill_fields: [detail*]
    value_format_name: gbp
  }
  #}
}

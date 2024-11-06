include: "/looker/views/dbt_deel_it/base/fact_deel_it_fixed_assets_daily.view.lkml"

view: +fact_deel_it_fixed_assets_daily {
  ## Owner: 'PETE_OWLETT' ;;
  ## Created date: 20241024 ;;
  ## Updated date: 20241024 ;;
  ## Description: 'Extended fact_deel_it_fixed_assets view' ;;

  ##################
  # ------SETS------#
  ##################

  #{
    set: detail {
      fields: [date_day_date, fixed_asset_type, hofy_subsidiary_name, item_current_location_country_code, parent_product_category, product_brand_top_20]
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
    group_label: "Asset Values"
    type: sum
    sql: ${initial_cost_amount_gbp} ;;
    drill_fields: [detail*]
    value_format_name: gbp
  }
  measure: sum_net_book_value_amount_gbp {
    label: "Total Net Book Value (GBP)"
    group_label: "Asset Values"
    type: sum
    sql: ${net_book_value_amount_gbp} ;;
    drill_fields: [detail*]
    value_format_name: gbp
  }
  measure: sum_value_at_activation_amount_gbp {
    label: "Total Value at Activation (GBP)"
    group_label: "Asset Values"
    type: sum
    sql: ${value_at_activation_amount_gbp} ;;
    drill_fields: [detail*]
    value_format_name: gbp
  }
  #}
}

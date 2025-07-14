include: "../base/fact_deel_it_catalogue_daily.view.lkml"

view: +fact_deel_it_catalogue_daily {
  ## Owner: 'PETE_OWLETT' ;;
  ## Created date: 20241024 ;;
  ## Updated date: 20241024 ;;
  ## Description: 'Extended fact_deel_it_catalogue_daily view' ;;

  ##################
  # ------SETS------#
  ##################

  #{
    set: detail {
      fields: [
        country,
        is_core_country,
        product_name,
        product_category,
        product_brand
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
    measure: count_products {
      label: "Count Products Available"
      type: count_distinct
      sql: ${product_id} ;;
      drill_fields: [detail*]
      value_format_name: decimal_0 
    }

    measure: count_sku {
      label: "Count SKUs Available"
      type: count_distinct
      sql: ${sku} ;;
      drill_fields: [detail*]
      value_format_name: decimal_0 
    }
  #}
}

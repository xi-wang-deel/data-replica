include: "../base/fact_deel_it_items.view.lkml"

view: +fact_deel_it_items {
  ## Owner: 'Alcan' ;;
  ## Created date: 20250225 ;;
  ## Updated date: 20250225 ;;
  ## Description: 'Extended fact_deel_it_items view' ;;

  ##################
  # ------SETS------#
  ##################

  #{
  set: detail {
    fields: [
      id,
      serial_number,
      product_name,
      supplier_name,
      product_brand,
      product_category,
      status,
      ownership,
      item_location,
      assigned_organization_name
      ]
  }
  #}

  ##################
  # ---PARAMETERS---#
  ##################

  #{

  #}

  ##################
  # ---DIMENSIONS---#
  ##################

  #{

  #}

  ##################
  # ----MEASURES----#
  ##################

  #{

  measure: count_items {
    label: "Count Items"
    type: count_distinct
    sql: ${id};;
    description: "Count the number of items, where each item has an specific id. These include everything from laptops to chairs and monitors as well as smaller items. Basic measure that can be grouped by any of the dimensions available in fact_deel_it_items"
    drill_fields: [detail*]
  }


  #}
}

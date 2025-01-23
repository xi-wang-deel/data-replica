include: "/looker/views/dbt_deel_it/base/fact_deel_it_deliveries.view.lkml"

view: +fact_deel_it_deliveries {
  ## Owner: 'PETE_OWLETT' ;;
  ## Created date: 20241024 ;;
  ## Updated date: 20241024 ;;
  ## Description: 'Extended fact_deel_it_deliveries view' ;;

  ##################
  # ------SETS------#
  ##################

  #{
    set: detail {
      fields: [product_category, product_category, to_country_name, warehouse_country_code, is_main_hofy_warehouse]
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
    measure: avg_on_time_delivery {
      label: "Average On Time Delivery"
      group_label: "OTD Metrics"
      type: average
      sql: case when ${was_on_time_delivery} = 'yes' then 1 else 0 end ;;
      filters: [was_valid_otd_assignment: "yes"]
      drill_fields: [detail*]
      value_format: "0.0%"
    }

  measure: count_deliveries {
    label: "Count Deliveries"
    type: count_distinct
    sql: ${assignment_id};;
    filters: [was_valid_otd_assignment: "yes"]
    drill_fields: [detail*]
  }
  #}
}

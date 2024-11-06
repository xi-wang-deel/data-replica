include: "/looker/views/dbt_deel_it/base/fact_deel_it_orders.view.lkml"

view: +fact_deel_it_orders {
  ## Owner: 'PETE_OWLETT' ;;
  ## Created date: 20241024 ;;
  ## Updated date: 20241024 ;;
  ## Description: 'Extended fact_deel_it_orders view' ;;

  ##################
  # ------SETS------#
  ##################

  #{
    set: detail {
      fields: [to_country_region, to_country_is_core]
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
    measure: sum_issue_count {
      label: "Total Number of CS Issues"
      group_label: "Happy Order Metrics"
      type: sum
      sql: {issue_count} ;;
      drill_fields: [detail*]
    }
    measure: avg_was_nenc {
      label: "Rate of No Extra Communications Needed Orders"
      group_label: "Happy Order Metrics"
      type: average
      sql: case when {was_nenc} = 'yes' then 1 else 0 end ;;
      drill_fields: [detail*]
    }
    measure: avg_was_otif {
      label: "Rate of On Time In Full Orders"
      group_label: "Happy Order Metrics"
      type: average
      sql: case when {was_otif} = 'yes' then 1 else 0 end ;;
      drill_fields: [detail*]
    }
    measure: avg_was_happy_order {
      label: "Rate of Happy Orders"
      group_label: "Happy Order Metrics"
      type: average
      sql: case when {was_happy_order} = 'yes' then 1 else 0 end ;;
      drill_fields: [detail*]
    }
    measure: avg_was_request_fully_approved {
      label: "Rate of Orders Fully Approved"
      group_label: "Happy Order Metrics"
      type: average
      sql: case when {was_request_fully_approved} = 'yes' then 1 else 0 end ;;
      drill_fields: [detail*]
    }
    measure: avg_is_manager_order {
      label: "Rate of Manager Orders"
      group_label: "Happy Order Metrics"
      type: average
      sql: case when {is_manager_order} = 'yes' then 1 else 0 end ;;
      drill_fields: [detail*]
    }
  #}
}

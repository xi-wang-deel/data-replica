include: "/looker/views/dbt_revenue_service/base/fact_revenue_service_parallel_check.view.lkml"

view: +fact_revenue_service_parallel_check {

  ############
  #---SETS---#
  ############

  #{
  #}

  #########################
  #---CUSTOM DIMENSIONS---#
  #########################

  #{
  dimension: invoice_has_revenue {
    type: yesno
    sql: (${TABLE}.revenue_fr != 0) or (${TABLE}.revenue_rs != 0) ;;
    description: "Yes if revenue is not $0 in either revenue FR or RS."
  }
  #}

  ##################
  #--- MEASURES ---#
  ##################

  #{
  measure: pct_revenue_fr_to_rs {
    type: number
    value_format_name: percent_1
    label: "Pct Revenue FR vs RS"
    sql: div0(${revenue_rs}, ${revenue_fr}) ;;
    description: "Revenue RS divided by Revenue FR. Ideally it is 100% (when RS and FR are an exact match). This defaults to 0% if Revenue FR is $0."
  }

  measure: count_distinct_revenue_dates {
    type: count_distinct
    sql: ${revenue_date} ;;
    description: "Counts the number of distinct revenues dates (this model uses Finance Recognition Date)."
  }
  #}
}

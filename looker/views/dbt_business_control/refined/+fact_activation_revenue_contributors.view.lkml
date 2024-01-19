include: "/looker/views/dbt_business_control/base/fact_activation_revenue_contributors.view.lkml"
view: +fact_activation_revenue_contributors {

  ############
  #---SETS---#
  ############

  #{
  set: drill_details {
    fields: [
      contribution_month,
      contract_id,
      revenue_stream_id,
      is_revenue_contributor
    ]
  }
  #}

  ##################
  #--- MEASURES ---#
  ##################

  #{
  # TODO: reintroduce count once primary key is set
  # measure: count_revenue_contributors {
  #   type: count
  #   sql: ${contract_id} ;;
  #   filters: [
  #     is_revenue_contributor: "yes"
  #   ]
  #   description: "Number of revenue contributors"
  #   value_format_name: decimal_0
  #   drill_fields: [drill_details*]
  # }

  measure: count_distinct_revenue_contributors {
    type: count_distinct
    sql: ${contract_id} ;;
    filters: [
      is_revenue_contributor: "yes"
    ]
    description: "Number of distinct revenue contributors (based on contract ID)"
    value_format_name: decimal_0
    drill_fields: [drill_details*]
  }

  measure: count_distinct_activated {
    type: count_distinct
    filters: [
      is_activated: "yes"
    ]
    sql: ${contract_id} ;;
    description: "Number of distinct contract activations (based on contract ID)"
    value_format_name: decimal_0
    drill_fields: [drill_details*]
  }

  measure: count_distinct_deactivated {
    type: count_distinct
    filters: [
      is_deactivated: "yes"
    ]
    sql: ${contract_id} ;;
    description: "Number of contract deactivations (based on contract ID)"
    value_format_name: decimal_0
    drill_fields: [drill_details*]
  }

  measure: count_distinct_deactivated_negative {
    type: number
    sql:${count_distinct_deactivated}*(-1) ;;
    description: "Number of contract deactivations (based on contract ID) as a negative decimal"
    value_format_name: decimal_0
    drill_fields: [drill_details*]
  }

  measure: diff_distinct_activated_vs_deactivated {
    type: number
    sql: ${count_distinct_activated} - ${count_distinct_deactivated} ;;
    description: "Net number of distinct contract activations (activated - deactivated)"
    value_format_name: decimal_0
    drill_fields: [drill_details*]
  }
  #}
}

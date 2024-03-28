include: "/looker/views/dbt_business_control/base/fact_activation_payable_contracts.view.lkml"
view: +fact_activation_payable_contracts {

  ############
  #---SETS---#
  ############

  #{
  set: drill_details {
    fields: [
      contribution_month,
      contract_id,
      is_payable
    ]
  }
  #}

  ##################
  #--- MEASURES ---#
  ##################

  #{
  measure: count_payable_contracts{
    type: count
    filters: [
      is_payable: "yes"
    ]
    description: "Number of contract payables (based on contract ID). Allows counting of duplicate contract IDs in a given month."
    value_format_name: decimal_0
    drill_fields: [drill_details*]
  }

  measure: count_distinct_revenue_contributors {
    type: count_distinct
    sql: ${contract_id} ;;
    filters: [
      is_payable: "yes"
    ]
    description: "Number of distinct payable contracts (based on contract ID)"
    value_format_name: decimal_0
    drill_fields: [drill_details*]
  }

  measure: count_distinct_activated {
    type: count_distinct
    filters: [
      is_payable_activated: "yes"
    ]
    sql: ${contract_id} ;;
    description: "Number of distinct contract activations (based on contract ID)"
    value_format_name: decimal_0
    drill_fields: [drill_details*]
  }

  measure: count_distinct_deactivated {
    type: count_distinct
    filters: [
      is_payable_deactivated: "yes"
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

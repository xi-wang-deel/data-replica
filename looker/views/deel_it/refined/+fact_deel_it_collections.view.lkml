include: "../base/fact_deel_it_collections.view.lkml"

view: +fact_deel_it_collections {
  ## Owner: 'Alcan' ;;
  ## Created date: 20250225 ;;
  ## Updated date: 20250225 ;;
  ## Description: 'Extended fact_deel_it_collections view' ;;

  ##################
  # ------SETS------#
  ##################

  #{
  set: detail {
    fields: [contract_id, shipment_created_on_date, organization_name, from_country, collection_reason ]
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
  measure: count_assignments {
    label: "Count of Assignments"
    type: count
    drill_fields: [detail*]
    description: "One assignment per item. This meaasure counts all the assignments within the chosen shipment period"
    value_format_name: decimal_0 
  }

  measure: count_assignments_collected {
    label: "Count of Collected Assignments"
    type: count
    filters: [assignment_status: "collected"]
    drill_fields: [detail*]
    description: "This meaasure counts only the collected assignments within the chosen shipment period"
    value_format_name: decimal_0 
  }

  measure: avg_collection_success_rate {
    label: "Collection Success Rate"
    type: number
    sql: ${count_assignments_collected}/${count_assignments};;
    drill_fields: [detail*]
    description: "The percentage of assignments that were sucessfully collected, averaged by the chosen shipment period"
    value_format_name: percent_2
  }


  #}
}

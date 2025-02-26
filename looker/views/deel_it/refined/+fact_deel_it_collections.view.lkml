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
  measure: assignments_count {
    label: "Count of Assignments"
    type: count
    description: "One assignment per item. This meaasure counts all the assignments within the chosen shipment period"
  }

  measure: assignments_collected {
    label: "Count of Collected Assignments"
    type: count
    filters: [assignment_status: "collected"]
    description: "This meaasure counts only the collected assignments within the chosen shipment period"
  }

  measure: avg_collection_success_rate {
    label: "Collection Success Rate"
    type: number
    sql: ${assignments_collected}/${assignments_count};;
    value_format_name: percent_2
    description: "The percentage of assignments that were sucessfully collected, averaged by the chosen shipment period"
    drill_fields: [detail*]
  }


  #}
}

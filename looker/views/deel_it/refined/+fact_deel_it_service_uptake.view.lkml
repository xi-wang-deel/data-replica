include: "../base/fact_deel_it_service_uptake.view.lkml"

view: +fact_deel_it_service_uptake {
  ## Owner: 'Alcan' ;;
  ## Created date: 20250325 ;;
  ## Updated date: 20250325 ;;
  ## Description: 'Extended fact_deel_it_service_uptake view for OKRs' ;;

  ##################
  # ------SETS------#
  ##################

  #{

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

  # measure: count_service_categories {
  #   label: "Number of service categories used"
  #   type: count_distinct
  #   sql: ${service_category} ;;
  #   description: "Count of service categories used. Should only be used with organization_id"
  # }

  measure: count_service_categories {
    label: "Count service categories used"
    type: count_distinct
    sql: ${service_category} ;;
    description:"Count number of service categories used"
    # filters: [invoice_entry_id: "-no invoice entry", service_category: "-unknown service category"]
  }

  #}
}

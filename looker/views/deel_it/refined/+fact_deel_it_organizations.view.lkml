include: "../base/fact_deel_it_organizations.view.lkml"

view: +fact_deel_it_organizations {
  ## Owner: 'Alcan' ;;
  ## Created date: 20250303 ;;
  ## Updated date: 20250303 ;;
  ## Description: 'Extended fact_deel_it_organizations view' ;;

  ##################
  # ------SETS------#
  ##################

  #{
  set: detail {
    fields: [
      hofy_organization_id,
      deel_organization_uuid,
      is_deel_it_ready,
      deel_last_updated_at,
      organization_name,
      status,
      first_terms_and_conditions_name,
      latest_terms_and_conditions_name,
      has_enabled_hris,
      host_agent_enabled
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
  measure: organization_count {
    label: "Count of Organization"
    type: count
    description: "Number of organizations, groupable by date-time fields such as customer-since"
    drill_fields: [detail*]
  }

  measure: avg_tcv_first_90_days_gbp {
    label: "Average TCV, first 90 days in GBP"
    type: average
    sql: ${org_tcv_first_90days_gbp} ;;
    description: "Total TCV booked in first 90 days on the platform in GBP"
    value_format: "\"£\"0.00"
    drill_fields: [detail*]
  }

  measure: avg_tcv_first_90_days_gbp_per_user {
    label: "Average TCV per equipped user in GBP"
    type: average
    sql: ${tcv_gbp_per_user_equipped} ;;
    description: "Average TCV booked per equipped user in GBP"
    value_format: "\"£\"0.00"
    drill_fields: [detail*]
  }

  measure: avg_users_count {
    label: "Average Count of Users per Organization"
    type: average
    sql: ${count_all_users} ;;
    description: "Average count of all Deel IT users for this organization"
    value_format: "#.00"
    drill_fields: [detail*]
  }

  measure: avg_device_service_length {
    label: "Average Device Service Length"
    type: average
    sql: ${device_service_length} ;;
    description: "The average service length for all new contracts in months"
    value_format: "#.00"
    drill_fields: [detail*]
  }



  #}
}

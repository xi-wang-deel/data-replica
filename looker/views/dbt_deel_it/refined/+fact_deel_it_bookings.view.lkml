include: "/looker/views/dbt_deel_it/base/fact_deel_it_bookings.view.lkml"

view: +fact_deel_it_bookings {
  ## Owner: 'PETE_OWLETT' ;;
  ## Created date: 20240927 ;;
  ## Updated date: 20240927 ;;
  ## Description: 'Extended fact_deel_it_bookings view' ;;

  ##################
  # ------SETS------#
  ##################

  #{
  set: detail {
    fields: [contract_id, organization_id, company_size_segment, end_user_region, reporting_type]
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
  measure: tcv_booked_usd {
    label: "Total Contract Value Booked (USD)"
    group_label: "TCV"
    type: sum
    sql: ${tcv_usd} ;;
    drill_fields: [contract_id, organization_id, company_size_segment, end_user_region, reporting_type]
    value_format_name: usd
  }

  measure: tcv_discounted_usd {
    label: "Total Contract Value Discounted (USD)"
    group_label: "TCV"
    type: sum
    sql: ${tcv_discount_usd} ;;
    drill_fields: [contract_id, organization_id, company_size_segment, end_user_region, reporting_type]
    value_format_name: usd
  }

  measure: sales_rep_attainment_usd {
    label: "Sales Rep Attainment (USD)"
    group_label: "TCV"
    type: sum
    sql: ${attainment_usd} ;;
    drill_fields: [contract_id, organization_id, company_size_segment, end_user_region, reporting_type]
    value_format_name: usd
  }
  #}
}

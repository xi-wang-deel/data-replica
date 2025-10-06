include: "../base/fact_deel_it_bookings.view.lkml"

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
    fields: [
      contract_id,
      organization_id,
      organization_name,
      hofy_account_owner,
      company_size_segment,
      end_user_region,
      reporting_type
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
  measure: tcv_booked_usd {
    label: "Total Contract Value Booked (USD)"
    group_label: "TCV"
    type: sum
    sql: ${tcv_usd} ;;
    drill_fields: [detail*]
    description: "The total booked value of the total contract over its lifespan."
    value_format_name: usd
  }

  measure: tcv_discounted_usd {
    label: "Total Contract Value Discounted (USD)"
    group_label: "TCV"
    type: sum
    sql: ${tcv_discount_usd} ;;
    drill_fields: [detail*]
    description: "The amount discounted in the contract in total"
    value_format_name: usd
  }

  measure: sales_rep_attainment_usd {
    label: "Sales Rep Attainment (USD)"
    group_label: "TCV"
    type: sum
    sql: ${attainment_usd} ;;
    drill_fields: [detail*]
    description: "The attainment value of this contract or invoice for commission purposes in USD"
    value_format_name: usd
  }

  measure: contract_id_count {
    label: "Count of Contracts"
    group_label: "Contracts"
    type: count_distinct
    sql: ${contract_id} ;;
    drill_fields: [detail*]
    description: "The number of contracts signed"
  }
  #}
}

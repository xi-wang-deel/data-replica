include: "../base/fact_deel_it_contracts.view.lkml"

view: +fact_deel_it_contracts {
  ## Owner: 'PETE_OWLETT' ;;
  ## Created date: 20241024 ;;
  ## Updated date: 20241024 ;;
  ## Description: 'Extended fact_deel_it_contracts view' ;;

  ##################
  # ------SETS------#
  ##################

  #{
    set: detail {
      fields: [
        hofy_subsidiary_name,
        organization_name,
        account_executive_owner,
        contract_type,
        contract_status,
        customer_acquisition_channel_l1,
        product_category,
        parent_product_category,
        user_country_name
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
    measure: sum_total_contract_current_tcv_gbp {
      label: "Total Current Contract TCV (GBP)"
      group_label: "TCV"
      type: sum
      sql: ${total_contract_current_tcv_gbp} ;;
      drill_fields: [detail*]
      value_format_name: gbp
    }

    measure: sum_total_contract_initial_tcv_gbp {
      label: "Total Initial Contract TCV (GBP)"
      group_label: "TCV"
      type: sum
      sql: ${total_contract_initial_tcv_gbp} ;;
      drill_fields: [detail*]
      value_format_name: gbp
    }

  measure: sum_total_early_cancellation_fee {
    label: "Total Early Cancellation Fee"
    group_label: "Early Cancellations"
    type: sum
    sql: ${expected_early_cancellation_fee} ;;
    drill_fields: [detail*]
    value_format: "#.00"
    description: "Sum total of how much in expected early cancellation fees do we expect to receive if the contract is cancelled today. For rentals. "

    }

  measure: sum_expected_end_of_contract_purchase_price {
    label: "Total Expected End of Contract Purchase Price"
    group_label: "Early Cancellations"
    type: sum
    sql: ${expected_end_of_contract_purchase_price} ;;
    drill_fields: [detail*]
    value_format: "#.00"
    description: "Sum total of end of contract purchase price of items we expect to receive if the contract is cancelled today. For rentals."
    }


  #}
}

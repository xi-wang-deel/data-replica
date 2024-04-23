include: "/looker/views/dbt_payments/base/prepaid_billing_client_contracts.view.lkml"
view: +prepaid_billing_client_contracts  {


##################
#---VIEW ADMIN---#
##################

## Owner:'Bohdan Karasov' ;;
## Created date: 04/19/24 ;;
## Updated date: 04/19/24  ;;
## Description: This table stores an agreement between Deel and the client where it is defined they will pay an amount which will be used to pay Deel Fees. As a reward, Deel agrees to give the client an extra amount of credit only to pay Deel Fees. The invoice for the amount of the contract is created at the start date of the contract.;;


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [prepaid_billing_client_contract_id
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#################
#--- MEASURES ---#
#################

  measure: count_of_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "The number of unique organization_id"
  }

  measure: sum_amount_granted {
    type: sum
    sql: ${amount_granted} ;;
    drill_fields: [detail*]
    value_format_name: usd
    description: "The total amount of granted DBC"
  }

  measure: sum_prepaid_amount_total {
    type: sum
    sql: ${prepaid_amount_total} ;;
    drill_fields: [detail*]
    value_format_name: usd
    description: "The total amount of prepaid DBC"
  }

}

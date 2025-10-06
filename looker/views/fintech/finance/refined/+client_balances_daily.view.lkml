include: "../base/client_balances_daily.view.lkml"
view: +client_balances_daily {


##################
#---VIEW ADMIN---#
##################

## Owner:'MARIIA_KHAFIZOVA' ;;
## Created date: 2025-10-02


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{
  set: details {
    fields: [
    ]
  }

  dimension: client_balance_usd {
    type: number
    group_label: " USD"
    sql: ${general_funds_usd} + ${eor_early_invoicing_funds_usd} + ${prepaid_billing_credits_balance_usd} + ${deel_granted_credits_balance_usd} ;;
    value_format_name: currency_value_format
    description: "sum of all balances"
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

#################
#--- MEASURES ---#
#################

#{

  # count of orgs
  measure: count_organizations {
    type: count_distinct
    group_label: " Count Organizations"
    sql: ${organization_id} ;;
    description: "Count distinct transaction_id"
    drill_fields: [details*]
  }

  measure: count_organizations_positive_general_funds {
    type: count_distinct
    group_label: " Count Organizations"
    label: " Count Orgs - Positive General Funds"
    sql: iff(${general_funds_usd} > 0, ${organization_id}, null) ;;
    description: "Count distinct transaction_id with positive general funds"
    drill_fields: [details*]
  }

  measure: count_organizations_positive_eor_early_invoicing {
    type: count_distinct
    group_label: " Count Organizations"
    label: " Count Orgs - Positive EOR Early Invoicing"
    sql: iff(${eor_early_invoicing_funds_usd} > 0, ${organization_id}, null) ;;
    description: "Count distinct transaction_id with positive eor early invoicing"
    drill_fields: [details*]
  }

  measure: count_organizations_positive_prepaid_billing_credits {
    type: count_distinct
    group_label: " Count Organizations"
    label: " Count Orgs - Positive Prepaid Billing Credits"
    sql: iff(${prepaid_billing_credits_balance_usd} > 0, ${organization_id}, null) ;;
    description: "Count distinct transaction_id with positive prepaid billing credits"
    drill_fields: [details*]
  }

  measure: count_organizations_positive_deel_granted_credits {
    type: count_distinct
    group_label: " Count Organizations"
    label: " Count Orgs - Positive Deel Granted Credits"
    sql: iff(${deel_granted_credits_balance_usd} > 0, ${organization_id}, null) ;;
    description: "Count distinct transaction_id with positive deel granted credits"
    drill_fields: [details*]
  }

  # balance sum
  measure: total_general_funds_usd {
    type: sum
    sql: ${general_funds_usd} ;;
    value_format_name: currency_value_format
    description: "General funds balance in USD of an organization
    Includes all client balance transaction types except: EOR_FUNDING_PAY_IN, EOR_FUNDING_PAY_OUT"
  }

  measure: total_eor_early_invoicing_funds_usd {
    type: sum
    sql: ${eor_early_invoicing_funds_usd} ;;
    value_format_name: currency_value_format
    description: "EOR early invoicing funds balance in USD of an organization
    Includes transaction types: EOR_FUNDING_PAY_IN, EOR_FUNDING_PAY_OUT"
  }

  measure: total_prepaid_billing_credits_balance_usd {
    type: sum
    sql: ${prepaid_billing_credits_balance_usd} ;;
    value_format_name: currency_value_format
    description: "Prepaid billing credits balance of an organization, USD"
  }

  measure: total_deel_granted_credits_balance_usd {
    type: sum
    sql: ${deel_granted_credits_balance_usd} ;;
    value_format_name: currency_value_format
    description: "Deel granted credits balance of an organization, USD"
  }

  measure: total_client_balance_usd {
    type: sum
    sql: ${client_balance_usd} ;;
    value_format_name: currency_value_format
    description: "sum of all balances"
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

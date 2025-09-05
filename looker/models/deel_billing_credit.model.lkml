connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/fintech/payments/*/*.view.lkml"


# Specific other schemas includes, order alphabetically

include: "/looker/views/core/*/*dim_organization.view.lkml"

include: "/looker/views/deel_growth/salesforce/*/*salesforce_users.view.lkml"




################
#---EXPLORES---#
################

explore: fact_fee_balance_transactions {
  label: "Deel Billing Credits Balance"
  view_label: "» Deel Billing Credits Balance"
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_fee_balance_transactions.organization_id} = ${organization.id} ;;
  }
  join: account_owner {
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }
  join: deel_billing_credits {
    view_label: "CSM Issued DBC Details"
    from: deel_billing_credits
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_fee_balance_transactions.fee_balance_transaction_id} = ${deel_billing_credits.balance_transaction_id} ;;
  }
  join: customer_success_manager {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
  }
}

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

named_value_format: currency_value_format_2dec {
  value_format: "$0"
  # strict_value_format: yes
}

connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_payments_sorted/*.view.lkml"


################
#---EXPLORES---#
################

explore: sorted_subscription_history {
  label: "Sorted Subscriptions and Payments History"

  join: sorted_invoice {
    from: sorted_invoice
    type: left_outer
    relationship: many_to_many
    sql_on: ${sorted_subscription_history.subscription_id} = ${sorted_invoice.subscription_id} ;;
  }

  join: sorted_payment_intent {
    from: sorted_payment_intent
    type: left_outer
    relationship: many_to_one
    sql_on: ${sorted_invoice.payment_intent_id} = ${sorted_payment_intent.payment_intent_id} ;;
  }
}

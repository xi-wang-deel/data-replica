connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_payments_sorted/*.view.lkml"


################
#---EXPLORES---#
################

explore: sorted_subscription_history {
  label: "Sorted Subscriptions and Payments"
  join: sorted_payment_intent {
    from: sorted_payment_intent
    type: left_outer
    relationship: one_to_many
    sql_on: ${sorted_subscription_history.customer_id} = ${sorted_payment_intent.customer_id} ;;
  }
}
